#ifndef ONCEOVER_HARPER_H
#define ONCEOVER_HARPER_H
/// Checks English text. Returns a JSON array, or NULL on failure. Free it with onceover_harper_free.
/// Each item: {"start": Int, "end": Int, "kind": String, "rule": String, "message": String, "fixes": [String]}
/// start and end count UTF-16 units. `ignored_words` is a list of words, one per line.
char *onceover_harper_check(const char *text, const char *ignored_words);
void onceover_harper_free(char *result);
#endif
