//! C interface to Harper. The contract is in Sources/HarperBridge/include/onceover_harper.h.

mod rules;

use std::collections::HashSet;
use std::ffi::{CStr, CString, c_char};
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::ptr;
use std::sync::{Arc, Mutex, PoisonError};

use harper_core::linting::{FlatConfig, Lint, LintGroup, Suggestion};
use harper_core::spell::{Dictionary, FstDictionary, suggest_correct_spelling};
use harper_core::{Dialect, Document, TokenStringExt};
use serde_json::{Value, json};

/// Built on the first check, because the dictionary takes a moment to load.
static LINTERS: Mutex<Option<LintGroup>> = Mutex::new(None);

/// # Safety
/// Both pointers must be NULL or valid C strings.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn onceover_harper_check(
    text: *const c_char,
    ignored_words: *const c_char,
) -> *mut c_char {
    let (Some(text), Some(ignored)) = (unsafe { read(text) }, unsafe { read(ignored_words) }) else {
        return ptr::null_mut();
    };
    let result = catch_unwind(AssertUnwindSafe(|| check(text, ignored)));
    if result.is_err() {
        // The linters may be half way through a change. The next check builds new ones.
        *LINTERS.lock().unwrap_or_else(PoisonError::into_inner) = None;
    }
    result
        .ok()
        .and_then(|json| CString::new(json).ok())
        .map_or(ptr::null_mut(), CString::into_raw)
}

/// # Safety
/// `result` must come from `onceover_harper_check`, and must be freed only once.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn onceover_harper_free(result: *mut c_char) {
    if !result.is_null() {
        drop(unsafe { CString::from_raw(result) });
    }
}

unsafe fn read<'a>(pointer: *const c_char) -> Option<&'a str> {
    if pointer.is_null() {
        return Some("");
    }
    unsafe { CStr::from_ptr(pointer) }.to_str().ok()
}

fn check(text: &str, ignored_words: &str) -> String {
    let dictionary = FstDictionary::curated();
    let ignored: HashSet<String> = ignored_words
        .lines()
        .map(|word| word.trim().to_lowercase())
        .collect();
    let document = Document::new_plain_english(text, &dictionary);
    let source = document.get_source();

    let mut linters = LINTERS.lock().unwrap_or_else(PoisonError::into_inner);
    let found = linters
        .get_or_insert_with(|| new_linters(dictionary.clone()))
        .organized_lints(&document);
    drop(linters);

    let utf16 = utf16_offsets(source);
    let mut items: Vec<Value> = Vec::new();
    for (rule, lints) in found {
        for lint in lints {
            if ignored.contains(&lint.span.get_content_string(source).to_lowercase()) {
                continue;
            }
            items.push(json!({
                "start": utf16[lint.span.start],
                "end": utf16[lint.span.end],
                "kind": lint.lint_kind.to_string_key(),
                "rule": rule,
                "message": lint.message,
                "fixes": fixes(&lint, source),
            }));
        }
    }
    for token in document.iter_words() {
        let word = token.span.get_content_string(source).to_lowercase();
        if !ignored.contains(&word) && !is_fine(&word, &dictionary) {
            items.push(json!({
                "start": utf16[token.span.start],
                "end": utf16[token.span.end],
                "kind": "Spelling",
                "rule": "SpellCheck",
                "message": "This word is not in the dictionary",
                "fixes": close_words(&word, &dictionary),
            }));
        }
    }
    Value::Array(items).to_string()
}

/// Known words with at most two letters changed. Harper's own SpellCheck rule looks further away,
/// and that costs 0.8 seconds on each new thread.
fn close_words(word: &str, dictionary: &FstDictionary) -> Vec<String> {
    let letters: Vec<char> = word.chars().collect();
    suggest_correct_spelling(&letters, 5, 2, dictionary)
        .into_iter()
        .map(|word| word.iter().collect())
        .collect()
}

fn new_linters(dictionary: Arc<FstDictionary>) -> LintGroup {
    let mut config = FlatConfig::default();
    for rule in rules::ENABLED {
        config.set_rule_enabled(rule, true);
    }
    LintGroup::new_curated(dictionary, Dialect::American).with_lint_config(config)
}

/// Harper counts characters, but NSString counts UTF-16 units. One extra entry for the end of the text.
fn utf16_offsets(source: &[char]) -> Vec<usize> {
    let mut offsets = vec![0];
    let mut offset = 0;
    for character in source {
        offset += character.len_utf16();
        offsets.push(offset);
    }
    offsets
}

/// The full text that replaces the marked text, for each suggestion.
fn fixes(lint: &Lint, source: &[char]) -> Vec<String> {
    lint.suggestions
        .iter()
        .map(|suggestion| match suggestion {
            Suggestion::ReplaceWith(text) => text.iter().collect(),
            Suggestion::InsertAfter(text) => {
                lint.span.get_content_string(source) + &text.iter().collect::<String>()
            }
            Suggestion::Remove => String::new(),
        })
        .collect()
}

const PREFIXES: &[&str] = &[
    "un", "re", "de", "dis", "non", "pre", "sub", "over", "co", "inter", "anti", "auto", "micro", "multi", "super", "semi", "mis",
];

/// Harper checks American spelling, and does not know new compounds.
/// "colour", "hotfix", "unparsed" and "iterator's" are not typos.
fn is_fine(word: &str, dictionary: &FstDictionary) -> bool {
    let letters: Vec<char> = word.chars().collect();
    let base = word.trim_end_matches("'s").trim_end_matches("’s");
    dictionary.contains_word(&letters)
        || (base != word && is_fine(base, dictionary))
        || PREFIXES.iter().any(|prefix| {
            word.strip_prefix(prefix)
                .is_some_and(|rest| rest.len() >= 4 && dictionary.contains_exact_word_str(rest))
        })
        || (3..letters.len().saturating_sub(2)).any(|split| {
            dictionary.contains_exact_word(&letters[..split])
                && dictionary.contains_exact_word(&letters[split..])
        })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn items(text: &str, ignored: &str) -> Vec<Value> {
        serde_json::from_str(&check(text, ignored)).unwrap()
    }

    #[test]
    fn every_enabled_rule_exists() {
        let known = FlatConfig::new_curated();
        for rule in rules::ENABLED {
            assert!(known.has_rule(rule), "{rule}");
        }
    }

    #[test]
    fn offsets_are_utf16() {
        let found = items("😀 I recieve it", "");
        assert_eq!(found[0]["start"], 5);
        assert_eq!(found[0]["end"], 12);
        assert_eq!(found[0]["fixes"][0], "receive");
    }

    #[test]
    fn ignored_words_and_british_spelling_are_fine() {
        assert!(items("The colour of the unparsed hotfix", "").is_empty());
        assert!(items("Open grafanna", "Grafanna").is_empty());
    }

    #[test]
    fn null_and_invalid_text_do_not_crash() {
        unsafe {
            let empty = onceover_harper_check(ptr::null(), ptr::null());
            assert_eq!(CStr::from_ptr(empty).to_str().unwrap(), "[]");
            onceover_harper_free(empty);
            onceover_harper_free(ptr::null_mut());
            assert!(onceover_harper_check(c"\xff".as_ptr(), ptr::null()).is_null());
        }
    }

    #[test]
    fn many_threads_can_check() {
        std::thread::scope(|scope| {
            for _ in 0..8 {
                scope.spawn(|| assert_eq!(items("I recieve it", "").len(), 1));
            }
        });
    }
}
