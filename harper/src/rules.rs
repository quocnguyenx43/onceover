/// The Harper rules that we use. All others stay off, because a false alarm is worse than a miss.
/// Style, readability, wordiness, informal words and regional opinions are never here.
/// Sources/OnceoverCore/HarperRules.swift gives each rule a mistake group.
pub const ENABLED: &[&str] = &[
    // Spelling. lib.rs adds "SpellCheck" itself.
    "OpenCompounds",
    "Didnt",
    "EveryTime",
    // Verb tense
    "DidPast",
    "SimplePastToPastParticiple",
    "GetUsedTo",
    "UseToUsedTo",
    "ModalBeAdjective",
    "WillNonLemma",
    "DoubleModal",
    "SupposedTo",
    "ProgressiveNeedsBe",
    // Verb agreement
    "PronounVerbAgreement",
    "BeAgree",
    "IAmAgreement",
    // Articles
    "AnA",
    "AnotherAn",
    "AnAnother",
    // Prepositions
    "DependOf",
    "InterestedIn",
    "ArriveTo",
    "ScaredOf",
    "FascinatedBy",
    "DespiteOf",
    "FondOn",
    "SinceDuration",
    // Plurals
    "OneOfTheSingular",
    "ABitOfPlural",
    "MostOfTheTimes",
    "HumanBeings",
    // Phrasal verbs and collocations
    "Discuss",
    "LookForwardTo",
    "LookingForwardTo",
    "DoMistake",
    "TakeMedicine",
    "OpenTheLight",
    // Word choice
    "AdjectiveDoubleDegree",
    "MoreBetter",
    "ModalOf",
    "ThenThan",
    "LetsConfusion",
    "TheyreToTheir",
    "ToLoseTooLoose",
    "LessWorse",
    "FeelFell",
    "SafeToSave",
];
