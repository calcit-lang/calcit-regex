
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |regex
  :entries $ {} $ :default
    {} (:init-fn 'regex.test/main!) (:reload-fn 'regex.test/main!) (:target :native)
      :modules $ []
  :files $ {}
    'regex.core $ %{} 'FileEntry
      :defs $ {}
        'Pattern $ %{} 'CodeEntry
          :doc "|A regex source string or an owned compiled Regex. Native resource handles stay inside Regex rather than flowing through public pattern arguments."
          :code $ quote $ defunion Pattern String regex.core/Regex
          :schema $ quote UnionDef
          :tests $ [] $ %{} 'TestEntry (:name |source-and-compiled-patterns-preserve-results)
            :code $ quote $ let
                pattern $ re-pattern |\d+
                empty-pattern $ compile! |^
              assert= |\d+ $ re-source pattern
              assert= |\d+ $ re-source |\d+
              assert= (re-matches |a4 |\d+) (re-matches |a4 pattern)
              assert= (re-find |a4 |\d+) (re-find |a4 pattern)
              assert= (re-find-all |a1b2 |\d+) (re-find-all |a1b2 pattern)
              assert= (re-find-index |a4 |\d+) (re-find-index |a4 pattern)
              assert= (re-split |a1b2 |\d+) (re-split |a1b2 pattern)
              assert= (re-replace-all |a1b2 |\d+ |X) (re-replace-all |a1b2 pattern |X)
              assert= None $ re-find-option |abc pattern
              assert= (Some |) (re-find-option |abc empty-pattern)
              assert= None $ re-find-index-option |abc pattern
              re-drop pattern
              re-drop |\d+
              assert= |\d+ $ .source pattern
        'PatternHandle $ %{} 'CodeEntry
          :doc "|Internal native-transport union: regex source String or an opaque FfiResource handle. Not serializable."
          :code $ quote $ defunion PatternHandle String FfiResource
          :schema $ quote UnionDef
        'Regex $ %{} 'CodeEntry
          :doc "|Compiled regex constructor with RegexTrait methods attached."
          :code $ quote $ defstruct Regex (:handle FfiResource) (:impls RegexTrait)
          :schema $ quote StructDef
        'RegexImpl $ %{} 'CodeEntry
          :code $ quote $ defimpl Regex RegexTrait
            .matches? $ fn (self text) (re-matches text self)
            .find $ fn (self text) (re-find-option text self)
            .find-index $ fn (self text) (re-find-index-option text self)
            .find-all $ fn (self text) (re-find-all text self)
            .split $ fn (self text) (re-split text self)
            .replace-all $ fn (self text replacement) (re-replace-all text self replacement)
            .source $ fn (self) (re-source self)
          :schema $ quote Impl
        'RegexTrait $ %{} 'CodeEntry
          :doc "|Typed methods for reusable compiled regex patterns."
          :code $ quote $ deftrait RegexTrait
            .matches? $ Fn Self String $ -> Bool
            .find $ Fn Self String $ -> (Option String)
            .find-index $ Fn Self String $ -> (Option Number)
            .find-all $ Fn Self String $ -> (List String)
            .split $ Fn Self String $ -> (List String)
            .replace-all $ Fn Self String String $ -> String
            .source $ Fn Self $ -> String
          :schema $ quote Trait
        'compile $ %{} 'CodeEntry
          :doc "|Compile a regex pattern into Result<Regex, String> without raising on invalid syntax."
          :code $ quote $ defn compile (pattern)
            match
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_compile_result pattern
              (:ok handle)
                Result :ok $ Regex :handle $ decode-map-as handle 'FfiResource
              (:err message)
                Result :err $ decode-map-as message 'String
          :examples $ [] $ quote
            assert |invalid-pattern-should-return-err $ .err? $ compile |[
          :ffi $ {} (:backend :native) (:invoke :sync) (:symbol |re_compile_result) (:transport :edn-buffer-v1)
          :schema $ quote $ Fn String
            -> $ Result Regex String
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |compiled-methods-preserve-option-semantics)
            :code $ quote $ do
              assert |invalid-pattern-should-return-err $ .err? $ compile |[
              let
                  digits $ compile! |\d+
                  start $ compile! |^
                assert |find-digit $ &= |4 $ .unwrap (.find digits |a4)
                assert |missing-digit $ .none? $ .find digits |abc
                assert |empty-start-match $ &= | $ .unwrap (.find start |abc)
                assert |find-index $ &= 1 $ .unwrap (.find-index digits |a4)
                assert |find-all $ &= ([] |1 |2) (.find-all digits |a1b2)
                assert |replace-all $ &= |aXbX $ .replace-all digits |a1b2 |X
                assert |source $ &= |\d+ $ .source digits
        'compile! $ %{} 'CodeEntry
          :doc "|Compile a regex pattern and raise its validation message on failure."
          :code $ quote $ defn compile! (pattern)
            match (compile pattern)
              (:ok value) value
              (:err message) (raise message)
          :examples $ [] $ quote
            let
                pattern $ compile! |\d+
              assert |compiled-pattern-finds-digit $ &= (Some |4) (.find pattern |a4)
          :schema $ quote $ Fn String (-> Regex)
        'pattern-handle $ %{} 'CodeEntry
          :doc "|Internal native-transport projection: source String or the existing opaque FfiResource lease, validated by the Rust adapter. Do not serialize or expose this transport union publicly."
          :code $ quote $ defn pattern-handle (pattern)
            match pattern
              (String source) source
              (Regex compiled) (:handle compiled)
          :schema $ quote $ Fn Pattern (-> PatternHandle)
          :tests $ [] $ %{} 'TestEntry (:name |pattern-handle-unions-string-and-ffi-resource)
            :code $ quote $ let
                compiled $ compile! |\d+
                from-str $ pattern-handle |\d+
                from-compiled $ pattern-handle compiled
              assert= |\d+ $ match from-str
                (String s) s
                (FfiResource _r) |resource
              assert= |resource $ match from-compiled
                (String _s) |string
                (FfiResource _r) |resource
        're-drop $ %{} 'CodeEntry
          :code $ quote $ defn re-drop (pattern)
            &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_drop $ pattern-handle pattern
            , &unit
          :schema $ quote $ Fn Pattern (-> Unit)
        're-find $ %{} 'CodeEntry
          :code $ quote $ defn re-find (s pattern)
            decode-map-as
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_find s $ pattern-handle pattern
              , 'String
          :schema $ quote $ Fn String Pattern (-> String)
        're-find-all $ %{} 'CodeEntry
          :code $ quote $ defn re-find-all (s pattern)
            decode-map-as
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_find_all s $ pattern-handle pattern
              List String
          :schema $ quote $ Fn String Pattern
            -> $ List String
        're-find-index $ %{} 'CodeEntry
          :code $ quote $ defn re-find-index (s pattern)
            decode-map-as
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_find_index s $ pattern-handle pattern
              , 'Number
          :schema $ quote $ Fn String Pattern (-> Number)
        're-find-index-option $ %{} 'CodeEntry
          :doc "|Find the first match index as Option<Number> instead of using -1 as a sentinel."
          :code $ quote $ defn re-find-index-option (text pattern)
            let
                found $ &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_find_index_optional text $ pattern-handle pattern
              if (nil? found) None $ match (try-decode-map-as found Number)
                (:ok value) (Some value)
                _ $ raise "|regex native result has unexpected type"
          :ffi $ {} (:backend :native) (:invoke :sync) (:symbol |re_find_index_optional) (:transport :edn-buffer-v1)
          :schema $ quote $ Fn String Pattern
            -> $ Option Number
            :features :js-ffi
            :open :decode
        're-find-option $ %{} 'CodeEntry
          :doc "|Find the first match as Option<String>, preserving an empty match as Some empty-string."
          :code $ quote $ defn re-find-option (text pattern)
            let
                found $ &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_find_optional text $ pattern-handle pattern
              if (nil? found) None $ match (try-decode-map-as found String)
                (:ok value) (Some value)
                _ $ raise "|regex native result has unexpected type"
          :ffi $ {} (:backend :native) (:invoke :sync) (:symbol |re_find_optional) (:transport :edn-buffer-v1)
          :schema $ quote $ Fn String Pattern
            -> $ Option String
            :features :js-ffi
            :open :decode
        're-matches $ %{} 'CodeEntry
          :code $ quote $ defn re-matches (s pattern)
            decode-map-as
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_matches s $ pattern-handle pattern
              , 'Bool
          :schema $ quote $ Fn String Pattern (-> Bool)
        're-pattern $ %{} 'CodeEntry
          :doc "|Compile a source string into the public Regex wrapper. Invalid syntax still raises; automatic lease ownership and re-drop compatibility behavior are preserved."
          :code $ quote $ defn re-pattern (pattern) (compile! pattern)
          :schema $ quote $ Fn String (-> Regex)
        're-replace-all $ %{} 'CodeEntry
          :code $ quote $ defn re-replace-all (s pattern next)
            decode-map-as
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_replace_all s (pattern-handle pattern) next
              , 'String
          :schema $ quote $ Fn String Pattern String (-> String)
        're-source $ %{} 'CodeEntry
          :doc "|Read the source string from a String or compiled Regex pattern."
          :code $ quote $ defn re-source (pattern)
            decode-map-as
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_source $ pattern-handle pattern
              , 'String
          :ffi $ {} (:backend :native) (:invoke :sync) (:symbol |re_source) (:transport :edn-buffer-v1)
          :schema $ quote $ Fn Pattern (-> String)
        're-split $ %{} 'CodeEntry
          :code $ quote $ defn re-split (s pattern)
            decode-map-as
              &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_regex) |re_split s $ pattern-handle pattern
              List String
          :schema $ quote $ Fn String Pattern
            -> $ List String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns regex.core $ :require
          regex.$meta :refer $ calcit-dirname
          regex.util :refer $ get-dylib-path
    'regex.glob $ %{} 'FileEntry
      :defs $ {}
        'ClosureAcc $ %{} 'CodeEntry
          :doc "|Internal accumulator for epsilon closure traversal."
          :code $ quote $ defstruct ClosureAcc
            :active $ List Number
            :accepted Bool
          :schema $ quote StructDef
        'GlobClassParse $ %{} 'CodeEntry
          :doc "|Internal result of parsing a glob character class."
          :code $ quote $ defstruct GlobClassParse (:negated Bool)
            :ranges $ List GlobRange
            :next-idx Number
          :schema $ quote StructDef
        'GlobNfa $ %{} 'CodeEntry
          :doc "|Compiled glob automaton with indexed states and entry state id."
          :code $ quote $ defstruct GlobNfa
            :states $ List GlobState
            :start Number
          :schema $ quote StructDef
        'GlobRange $ %{} 'CodeEntry
          :doc "|Inclusive character code range [lo, hi] inside a glob character class."
          :code $ quote $ defstruct GlobRange (:lo Number) (:hi Number)
          :schema $ quote StructDef
        'GlobState $ %{} 'CodeEntry
          :doc "|Compiled NFA state for linear-time glob matching."
          :code $ quote $ defenum GlobState (:accept) (:lit Number Number) (:any Number) (:any-non-sep Number)
            :class Bool (List GlobRange) Number
            :class-non-sep Bool (List GlobRange) Number
            :split Number Number
          :schema $ quote EnumDef
        'GlobToken $ %{} 'CodeEntry (:doc "|Parsed token of a glob pattern.")
          :code $ quote $ defenum GlobToken (:lit Number) (:any) (:any-non-sep)
            :class Bool $ List GlobRange
            :class-non-sep Bool $ List GlobRange
            :star-any
            :star-non-sep
            :globstar-dir
          :schema $ quote EnumDef
        'class-match? $ %{} 'CodeEntry
          :doc "|Check whether char code ch matches a possibly negated character class."
          :code $ quote $ defn class-match? (negated ranges ch)
            let
                hit $ range-list-match? ranges ch
              if negated (not hit) hit
          :schema $ quote $ Fn Bool (List GlobRange) Number (-> Bool)
        'compile-glob $ %{} 'CodeEntry
          :doc "|Compile a glob pattern string into a linear-time GlobNfa."
          :code $ quote $ defn compile-glob (pattern path-mode?)
            let
                tokens $ parse-glob-tokens (string-to-codes pattern) path-mode?
                init-states $ [] $ GlobState :accept
                go $ fn (idx states next-id)
                  if (&< idx 0) (GlobNfa :states states :start next-id)
                    let
                        out $ compile-glob-token states (&list:nth tokens idx) next-id
                      recur (&- idx 1) (:states out) (:start out)
              go
                &- (&list:count tokens) 1
                , init-states 0
          :schema $ quote $ Fn String Bool (-> GlobNfa)
        'compile-glob-token $ %{} 'CodeEntry
          :doc "|Compile a single GlobToken into states transitioning to next-state."
          :code $ quote $ defn compile-glob-token (states tok next-state)
            match tok
              (:lit c)
                let
                    id $ &list:count states
                  GlobNfa :states
                    &list:append states $ GlobState :lit c next-state
                    , :start id
              (:any)
                let
                    id $ &list:count states
                  GlobNfa :states
                    &list:append states $ GlobState :any next-state
                    , :start id
              (:any-non-sep)
                let
                    id $ &list:count states
                  GlobNfa :states
                    &list:append states $ GlobState :any-non-sep next-state
                    , :start id
              (:class neg ranges)
                let
                    id $ &list:count states
                  GlobNfa :states
                    &list:append states $ GlobState :class neg ranges next-state
                    , :start id
              (:class-non-sep neg ranges)
                let
                    id $ &list:count states
                  GlobNfa :states
                    &list:append states $ GlobState :class-non-sep neg ranges next-state
                    , :start id
              (:star-any)
                let
                    s-id $ &list:count states
                    body-id $ &+ s-id 1
                    s1 $ &list:append states $ GlobState :split body-id next-state
                    s2 $ &list:append s1 $ GlobState :any s-id
                  GlobNfa :states s2 :start s-id
              (:star-non-sep)
                let
                    s-id $ &list:count states
                    body-id $ &+ s-id 1
                    s1 $ &list:append states $ GlobState :split body-id next-state
                    s2 $ &list:append s1 $ GlobState :any-non-sep s-id
                  GlobNfa :states s2 :start s-id
              (:globstar-dir)
                let
                    s-id $ &list:count states
                    loop-id $ &+ s-id 1
                    slash-id $ &+ s-id 2
                    char-id $ &+ s-id 3
                    s1 $ &list:append states $ GlobState :split loop-id next-state
                    s2 $ &list:append s1 $ GlobState :split slash-id char-id
                    s3 $ &list:append s2 $ GlobState :lit 47 s-id
                    s4 $ &list:append s3 $ GlobState :any-non-sep loop-id
                  GlobNfa :states s4 :start s-id
          :schema $ quote $ Fn (List GlobState) GlobToken Number (-> GlobNfa)
        'glob-closure $ %{} 'CodeEntry
          :doc "|Compute epsilon closure of seed states in a GlobNfa."
          :code $ quote $ defn glob-closure (states seeds)
            let
                n-states $ &list:count states
                init-visited $ make-bool-list n-states
                go $ fn (stack visited active accepted)
                  let
                      slen $ &list:count stack
                    if (&= slen 0) (ClosureAcc :active active :accepted accepted)
                      let
                          top-idx $ &- slen 1
                          sid $ &list:nth stack top-idx
                          rest-stack $ &list:butlast stack
                        if (&list:nth visited sid) (recur rest-stack visited active accepted)
                          let
                              next-visited $ &list:assoc visited sid true
                            match (&list:nth states sid)
                              (:accept) (recur rest-stack next-visited active true)
                              (:split o1 o2)
                                let
                                    st1 $ &list:append rest-stack o2
                                    st2 $ &list:append st1 o1
                                  recur st2 next-visited active accepted
                              _ $ recur rest-stack next-visited (&list:append active sid) accepted
              go seeds init-visited ([]) false
          :schema $ quote $ Fn (List GlobState) (List Number) (-> ClosureAcc)
        'glob-filter $ %{} 'CodeEntry
          :doc "|Filter a list of strings, keeping only items matching the glob pattern."
          :code $ quote $ defn glob-filter (pattern items)
            let
                nfa $ compile-glob pattern false
              &list:filter items $ fn (item) (run-glob-nfa nfa item)
          :examples $ [] $ quote
            assert= ([] |a.cirru |b.cirru)
              glob-filter |*.cirru $ [] |a.cirru |readme.md |b.cirru
          :schema $ quote $ Fn String (List String)
            -> $ List String
          :tests $ [] $ %{} 'TestEntry (:name |glob-filter-selects-matching-items)
            :code $ quote $ do
              assert= ([] |a.cirru |b.cirru)
                glob-filter |*.cirru $ [] |a.cirru |readme.md |b.cirru
              assert= ([])
                glob-filter |*.rs $ [] |a.cirru |b.md
              assert= ([] |v1 |v2)
                glob-filter |v[0-9] $ [] |v1 |v2 |v10 |va
        'glob-match? $ %{} 'CodeEntry
          :doc "|Match text against a glob pattern in linear time. '*' matches any sequence of characters (including '/'), '?' matches any single character, '[abc]'/'[a-z]'/'[!abc]'/'[^abc]' match character classes, and '\\' escapes the next character."
          :code $ quote $ defn glob-match? (pattern text)
            run-glob-nfa (compile-glob pattern false) text
          :examples $ []
            quote $ assert= true $ glob-match? |*.cirru |src/main.cirru
            quote $ assert= false $ glob-match? |file-?.txt |file-12.txt
          :schema $ quote $ Fn String String (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |glob-match-basic-wildcards-and-classes)
            :code $ quote $ do
              assert= true $ glob-match? |hello |hello
              assert= false $ glob-match? |hello |world
              assert= true $ glob-match? | |
              assert= false $ glob-match? | |a
              assert= true $ glob-match? |* |
              assert= true $ glob-match? |* |src/a/b.cirru
              assert= true $ glob-match? |*.cirru |src/main.cirru
              assert= true $ glob-match? |a?c |abc
              assert= false $ glob-match? |a?c |ac
              assert= false $ glob-match? |a?c |abbc
              assert= true $ glob-match? |[abc] |b
              assert= false $ glob-match? |[abc] |d
              assert= true $ glob-match? |[a-z][0-9] |k7
              assert= false $ glob-match? |[a-z][0-9] |K7
              assert= true $ glob-match? |[!0-9] |a
              assert= false $ glob-match? |[!0-9] |5
              assert= true $ glob-match? |[^a-z] |Z
              assert= false $ glob-match? |[^a-z] |m
              assert= true $ glob-match? |a\*b |a*b
              assert= false $ glob-match? |a\*b |axxb
              assert= true $ glob-match? |a\?b |a?b
              assert= false $ glob-match? |a\?b |axb
              assert= true $ glob-match? |a\[b |a[b
              assert= true $ glob-match? |a\\b |a\b
              assert= true $ glob-match? |[a |[a
              assert= false $ glob-match? |*a*a*a*a*a*a*a*a*b |aaaaaaaaaaaaaaaaaaaaaaaaac
        'glob-step $ %{} 'CodeEntry
          :doc "|Advance active glob NFA states by one input character code."
          :code $ quote $ defn glob-step (states active ch)
            let
                n $ &list:count active
                go $ fn (i acc)
                  if (&>= i n) acc $ let
                      sid $ &list:nth active i
                      next-acc $ match (&list:nth states sid)
                        (:lit code nxt)
                          if (&= ch code) (&list:append acc nxt) acc
                        (:any nxt) (&list:append acc nxt)
                        (:any-non-sep nxt)
                          if (not= ch 47) (&list:append acc nxt) acc
                        (:class neg ranges nxt)
                          if (class-match? neg ranges ch) (&list:append acc nxt) acc
                        (:class-non-sep neg ranges nxt)
                          if
                            and (not= ch 47) (class-match? neg ranges ch)
                            &list:append acc nxt
                            , acc
                        _ acc
                    recur (&+ i 1) next-acc
              go 0 $ []
          :schema $ quote $ Fn (List GlobState) (List Number) Number
            -> $ List Number
        'make-bool-list $ %{} 'CodeEntry (:doc "|Create a list of n false booleans.")
          :code $ quote $ defn make-bool-list (n)
            let
                go $ fn (i acc)
                  if (&>= i n) acc $ recur (&+ i 1) (&list:append acc false)
              go 0 $ []
          :schema $ quote $ Fn Number
            -> $ List Bool
        'parse-glob-class $ %{} 'CodeEntry
          :doc "|Parse a [...] character class starting right after '[', returning None if unclosed."
          :code $ quote $ defn parse-glob-class (codes start len)
            if (&>= start len) None $ let
                first-ch $ &list:nth codes start
                negated $ or (&= first-ch 33) (&= first-ch 94)
                init-idx $ if negated (&+ start 1) start
                go $ fn (idx ranges first?)
                  if (&>= idx len) None $ let
                      ch $ &list:nth codes idx
                    if
                      and (not first?) (&= ch 93)
                      Some $ GlobClassParse :negated negated :ranges ranges :next-idx $ &+ idx 1
                      let
                          c1 $ if
                            and (&= ch 92)
                              &< (&+ idx 1) len
                            &list:nth codes $ &+ idx 1
                            , ch
                          after-c1 $ if
                            and (&= ch 92)
                              &< (&+ idx 1) len
                            &+ idx 2
                            &+ idx 1
                        if
                          and
                            &< (&+ after-c1 1) len
                            &= (&list:nth codes after-c1) 45
                            not=
                              &list:nth codes $ &+ after-c1 1
                              , 93
                          let
                              r-idx $ &+ after-c1 1
                              r-ch $ &list:nth codes r-idx
                              c2 $ if
                                and (&= r-ch 92)
                                  &< (&+ r-idx 1) len
                                &list:nth codes $ &+ r-idx 1
                                , r-ch
                              after-c2 $ if
                                and (&= r-ch 92)
                                  &< (&+ r-idx 1) len
                                &+ r-idx 2
                                &+ r-idx 1
                            recur after-c2
                              &list:append ranges $ GlobRange :lo c1 :hi c2
                              , false
                          recur after-c1
                            &list:append ranges $ GlobRange :lo c1 :hi c1
                            , false
              go init-idx ([]) true
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Option GlobClassParse
        'parse-glob-tokens $ %{} 'CodeEntry
          :doc "|Tokenize a glob pattern into GlobToken list for either general or path-aware matching."
          :code $ quote $ defn parse-glob-tokens (codes path-mode?)
            let
                len $ &list:count codes
                go $ fn (i acc)
                  if (&>= i len) acc $ let
                      c $ &list:nth codes i
                    cond
                        &= c 92
                        if
                          &< (&+ i 1) len
                          recur (&+ i 2)
                            &list:append acc $ GlobToken :lit $ &list:nth codes (&+ i 1)
                          recur (&+ i 1)
                            &list:append acc $ GlobToken :lit 92
                      (&= c 42)
                        if (not path-mode?)
                          let
                              next-i $ skip-stars codes i len
                            recur next-i $ &list:append acc $ GlobToken :star-any
                          if
                            and
                              &< (&+ i 1) len
                              &=
                                &list:nth codes $ &+ i 1
                                , 42
                            let
                                j $ skip-stars codes i len
                                at-seg-start $ or (&= i 0)
                                  &=
                                    &list:nth codes $ &- i 1
                                    , 47
                              if
                                and at-seg-start (&< j len)
                                  &= (&list:nth codes j) 47
                                recur (&+ j 1)
                                  &list:append acc $ GlobToken :globstar-dir
                                recur j $ &list:append acc $ GlobToken :star-any
                            recur (&+ i 1)
                              &list:append acc $ GlobToken :star-non-sep
                      (&= c 63)
                        let
                            tok $ if path-mode? (GlobToken :any-non-sep) (GlobToken :any)
                          recur (&+ i 1) (&list:append acc tok)
                      (&= c 91)
                        match
                          parse-glob-class codes (&+ i 1) len
                          (:some parsed)
                            let
                                tok $ if path-mode?
                                  GlobToken :class-non-sep (:negated parsed) (:ranges parsed)
                                  GlobToken :class (:negated parsed) (:ranges parsed)
                              recur (:next-idx parsed) (&list:append acc tok)
                          (:none)
                            recur (&+ i 1)
                              &list:append acc $ GlobToken :lit 91
                      true $ recur (&+ i 1)
                        &list:append acc $ GlobToken :lit c
              go 0 $ []
          :schema $ quote $ Fn (List Number) Bool
            -> $ List GlobToken
        'path-glob-filter $ %{} 'CodeEntry
          :doc "|Filter a list of paths, keeping only items matching the path-aware glob pattern."
          :code $ quote $ defn path-glob-filter (pattern paths)
            let
                nfa $ compile-glob pattern true
              &list:filter paths $ fn (item) (run-glob-nfa nfa item)
          :examples $ [] $ quote
            assert= ([] |src/a.cirru |src/sub/b.cirru)
              path-glob-filter |src/**/*.cirru $ [] |src/a.cirru |src/sub/b.cirru |docs/c.cirru
          :schema $ quote $ Fn String (List String)
            -> $ List String
          :tests $ [] $ %{} 'TestEntry (:name |path-glob-filter-selects-matching-paths)
            :code $ quote $ do
              assert= ([] |src/a.cirru |src/sub/b.cirru)
                path-glob-filter |src/**/*.cirru $ [] |src/a.cirru |src/sub/b.cirru |docs/c.cirru
              assert= ([] |src/a.cirru)
                path-glob-filter |src/*.cirru $ [] |src/a.cirru |src/sub/b.cirru
        'path-glob-match? $ %{} 'CodeEntry
          :doc "|Match a slash-separated path against a path glob pattern in linear time. '*' and '?' match within a single segment (not '/'), while '**' matches across '/' and '**/' matches zero or more directory segments."
          :code $ quote $ defn path-glob-match? (pattern path)
            run-glob-nfa (compile-glob pattern true) path
          :examples $ []
            quote $ assert= true $ path-glob-match? |src/**/*.cirru |src/a/b/main.cirru
            quote $ assert= false $ path-glob-match? |src/*.cirru |src/a/main.cirru
          :schema $ quote $ Fn String String (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |path-glob-match-segments-and-globstar)
            :code $ quote $ do
              assert= true $ path-glob-match? |src/*.cirru |src/main.cirru
              assert= false $ path-glob-match? |src/*.cirru |src/sub/main.cirru
              assert= true $ path-glob-match? |src/**/*.cirru |src/main.cirru
              assert= true $ path-glob-match? |src/**/*.cirru |src/a/main.cirru
              assert= true $ path-glob-match? |src/**/*.cirru |src/a/b/c/main.cirru
              assert= true $ path-glob-match? |src/**/main.cirru |src/main.cirru
              assert= true $ path-glob-match? |src/**/main.cirru |src/a/b/main.cirru
              assert= false $ path-glob-match? |src/**/main.cirru |src/xmain.cirru
              assert= true $ path-glob-match? |**/test.cirru |test.cirru
              assert= true $ path-glob-match? |**/test.cirru |a/b/test.cirru
              assert= false $ path-glob-match? |**/test.cirru |xtest.cirru
              assert= true $ path-glob-match? |docs/** |docs/a/b.md
              assert= false $ path-glob-match? |a?b |a/b
              assert= false $ path-glob-match? |a[^x]b |a/b
              assert= true $ path-glob-match? |a[^x]b |ayb
        'range-list-match? $ %{} 'CodeEntry
          :doc "|Check whether char code ch falls within any inclusive range in ranges."
          :code $ quote $ defn range-list-match? (ranges ch)
            let
                n $ &list:count ranges
                go $ fn (i)
                  if (&>= i n) false $ let
                      r $ &list:nth ranges i
                    if
                      and
                        &>= ch $ :lo r
                        &<= ch $ :hi r
                      , true $ recur $ &+ i 1
              go 0
          :schema $ quote $ Fn (List GlobRange) Number (-> Bool)
        'run-glob-nfa $ %{} 'CodeEntry
          :doc "|Run a compiled GlobNfa against text in O(|pattern| * |text|) time."
          :code $ quote $ defn run-glob-nfa (nfa text)
            let
                states $ :states nfa
                codes $ string-to-codes text
                len $ &list:count codes
                init-cl $ glob-closure states $ [] (:start nfa)
                go $ fn (i cl)
                  if (&>= i len) (:accepted cl)
                    let
                        next-seeds $ glob-step states (:active cl) (&list:nth codes i)
                      if
                        &= (&list:count next-seeds) 0
                        , false $ recur (&+ i 1) (glob-closure states next-seeds)
              go 0 init-cl
          :schema $ quote $ Fn GlobNfa String (-> Bool)
        'skip-stars $ %{} 'CodeEntry
          :doc "|Advance index past any consecutive '*' characters."
          :code $ quote $ defn skip-stars (codes idx len)
            if
              and (&< idx len)
                &= (&list:nth codes idx) 42
              recur codes (&+ idx 1) len
              , idx
          :schema $ quote $ Fn (List Number) Number Number (-> Number)
        'string-to-codes $ %{} 'CodeEntry
          :doc "|Convert a string into a list of Unicode scalar char codes."
          :code $ quote $ defn string-to-codes (s)
            let
                chars $ split s |
              &list:map chars $ fn (ch) (get-char-code ch)
          :schema $ quote $ Fn String
            -> $ List Number
      :ns $ %{} 'NsEntry
        :doc "|100% pure Static Core glob and path-glob matching (Native, JS, and WASM/WASI)."
        :code $ quote $ ns regex.glob
    'regex.nfa $ %{} 'FileEntry
      :defs $ {}
        'CharClassItem $ %{} 'CodeEntry
          :doc "|Element inside a regex character class: inclusive code range or shorthand class."
          :code $ quote $ defenum CharClassItem (:range Number Number) (:digit Bool) (:word Bool) (:space Bool)
          :schema $ quote EnumDef
        'CharMatcher $ %{} 'CodeEntry
          :doc "|Single-character matcher for a Thompson NFA transition."
          :code $ quote $ defenum CharMatcher (:any-non-newline) (:literal Number)
            :char-class Bool $ List CharClassItem
            :digit Bool
            :word Bool
            :space Bool
          :schema $ quote EnumDef
        'ClassItemOut $ %{} 'CodeEntry
          :doc "|Internal result of parsing one character-class item."
          :code $ quote $ defstruct ClassItemOut (:item CharClassItem)
            :literal-code $ Option Number
            :next-idx Number
          :schema $ quote StructDef
        'ClosureOut $ %{} 'CodeEntry
          :doc "|Internal result of NFA epsilon closure at a string position."
          :code $ quote $ defstruct ClosureOut
            :active $ List Number
            :matched Bool
          :schema $ quote StructDef
        'CompileOut $ %{} 'CodeEntry
          :doc "|Internal result of compiling an AST node into NFA states."
          :code $ quote $ defstruct CompileOut
            :states $ List NfaState
            :entry Number
          :schema $ quote StructDef
        'CompiledPattern $ %{} 'CodeEntry
          :doc "|Compiled linear-time Thompson NFA regex pattern."
          :code $ quote $ defstruct CompiledPattern (:source String)
            :states $ List NfaState
            :start Number
          :schema $ quote StructDef
        'NfaState $ %{} 'CodeEntry (:doc "|Indexed state of a Thompson NFA.")
          :code $ quote $ defenum NfaState (:match) (:char CharMatcher Number) (:epsilon Number) (:split Number Number) (:anchor-start Number) (:anchor-end Number)
          :schema $ quote EnumDef
        'ParseOut $ %{} 'CodeEntry
          :doc "|Internal parser result carrying an AST node and next index."
          :code $ quote $ defstruct ParseOut (:ast RegexAst) (:next-idx Number)
          :schema $ quote StructDef
        'RegexAst $ %{} 'CodeEntry (:doc "|Parsed regular expression AST.")
          :code $ quote $ defenum RegexAst (:empty) (:matcher CharMatcher) (:anchor-start) (:anchor-end)
            :concat $ List RegexAst
            :alt RegexAst RegexAst
            :star RegexAst
            :plus RegexAst
            :opt RegexAst
          :schema $ quote EnumDef
        'RegexMatch $ %{} 'CodeEntry
          :doc "|A single regex match with matched text and character-indexed [start, end) span."
          :code $ quote $ defstruct RegexMatch (:text String) (:start Number) (:end Number)
          :schema $ quote StructDef
        'class-item-match? $ %{} 'CodeEntry
          :doc "|Check whether char code ch matches a single CharClassItem."
          :code $ quote $ defn class-item-match? (item ch)
            match item
              (:range lo hi)
                and (&>= ch lo) (&<= ch hi)
              (:digit neg)
                if neg
                  not $ is-digit? ch
                  is-digit? ch
              (:word neg)
                if neg
                  not $ is-word? ch
                  is-word? ch
              (:space neg)
                if neg
                  not $ is-space? ch
                  is-space? ch
          :schema $ quote $ Fn CharClassItem Number (-> Bool)
        'class-items-match? $ %{} 'CodeEntry
          :doc "|Check whether char code ch matches any item in a character class."
          :code $ quote $ defn class-items-match? (items ch)
            let
                n $ &list:count items
                go $ fn (i)
                  if (&>= i n) false $ if
                    class-item-match? (&list:nth items i) ch
                    , true $ recur (&+ i 1)
              go 0
          :schema $ quote $ Fn (List CharClassItem) Number (-> Bool)
        'compile $ %{} 'CodeEntry
          :doc "|Compile a regex pattern string into a linear-time Thompson NFA CompiledPattern, returning Result :err on invalid syntax."
          :code $ quote $ defn compile (pattern)
            match (parse-regex pattern)
              (:err msg) (Result :err msg)
              (:ok ast)
                let
                    init-states $ [] $ NfaState :match
                    out $ compile-ast init-states ast 0
                  Result :ok $ CompiledPattern :source pattern :states (:states out) :start $ :entry out
          :examples $ []
            quote $ assert= true $ .ok? (compile |\d+)
            quote $ assert= true $ .err? (compile |[unclosed)
          :schema $ quote $ Fn String
            -> $ Result CompiledPattern String
          :tests $ [] $ %{} 'TestEntry (:name |compile-valid-and-malformed-patterns)
            :code $ quote $ do
              assert= true $ .ok? $ compile |abc
              assert= true $ .ok? $ compile "|(a+)+b"
              assert= true $ .ok? $ compile |^[a-z0-9_]+\.\w+$
              assert= true $ .err? $ compile "|(abc"
              assert= true $ .err? $ compile "|abc)"
              assert= true $ .err? $ compile |[abc
              assert= true $ .err? $ compile |*abc
              assert= true $ .err? $ compile |+abc
              assert= true $ .err? $ compile |?abc
              assert= true $ .err? $ compile |a**
              assert= true $ .err? $ compile |a|*
              assert= true $ .err? $ compile |^*
              assert= true $ .err? $ compile |abc\
              assert= true $ .err? $ compile |[z-a]
        'compile-ast $ %{} 'CodeEntry
          :doc "|Compile a RegexAst node into indexed Thompson NFA states transitioning to next-id."
          :code $ quote $ defn compile-ast (states ast next-id)
            match ast
              (:empty) (CompileOut :states states :entry next-id)
              (:matcher m)
                let
                    id $ &list:count states
                  CompileOut :states
                    &list:append states $ NfaState :char m next-id
                    , :entry id
              (:anchor-start)
                let
                    id $ &list:count states
                  CompileOut :states
                    &list:append states $ NfaState :anchor-start next-id
                    , :entry id
              (:anchor-end)
                let
                    id $ &list:count states
                  CompileOut :states
                    &list:append states $ NfaState :anchor-end next-id
                    , :entry id
              (:concat items)
                let
                    go $ fn (idx cur-states target)
                      if (&< idx 0) (CompileOut :states cur-states :entry target)
                        let
                            out $ compile-ast cur-states (&list:nth items idx) target
                          recur (&- idx 1) (:states out) (:entry out)
                  go
                    &- (&list:count items) 1
                    , states next-id
              (:alt left right)
                let
                    l-out $ compile-ast states left next-id
                    r-out $ compile-ast (:states l-out) right next-id
                    id $ &list:count $ :states r-out
                    s2 $ &list:append (:states r-out)
                      NfaState :split (:entry l-out) (:entry r-out)
                  CompileOut :states s2 :entry id
              (:opt inner)
                let
                    in-out $ compile-ast states inner next-id
                    id $ &list:count $ :states in-out
                    s2 $ &list:append (:states in-out)
                      NfaState :split (:entry in-out) next-id
                  CompileOut :states s2 :entry id
              (:star inner)
                let
                    split-id $ &list:count states
                    reserved $ &list:append states $ NfaState :epsilon 0
                    in-out $ compile-ast reserved inner split-id
                    patched $ &list:assoc (:states in-out) split-id $ NfaState :split (:entry in-out) next-id
                  CompileOut :states patched :entry split-id
              (:plus inner)
                let
                    split-id $ &list:count states
                    reserved $ &list:append states $ NfaState :epsilon 0
                    in-out $ compile-ast reserved inner split-id
                    patched $ &list:assoc (:states in-out) split-id $ NfaState :split (:entry in-out) next-id
                  CompileOut :states patched :entry $ :entry in-out
          :schema $ quote $ Fn (List NfaState) RegexAst Number (-> CompileOut)
        'find $ %{} 'CodeEntry
          :doc "|Find the first (leftmost-longest) match in text as Option<RegexMatch>."
          :code $ quote $ defn find (pattern text)
            find-from-codes pattern text (string-to-codes text) 0
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |\d+
              assert=
                Some $ RegexMatch :text |42 :start 2 :end 4
                regex.nfa/find p |id42x
          :schema $ quote $ Fn CompiledPattern String
            -> $ Option RegexMatch
          :tests $ [] $ %{} 'TestEntry (:name |find-returns-leftmost-longest-match)
            :code $ quote $ do
              let
                  p $ .unwrap $ compile |\d+
                  p-alt $ .unwrap $ compile |cat|caterpillar
                  p-start $ .unwrap $ compile |^
                assert=
                  Some $ RegexMatch :text |42 :start 2 :end 4
                  regex.nfa/find p |id42x99
                assert= None $ regex.nfa/find p |nodigits
                assert=
                  Some $ RegexMatch :text |caterpillar :start 4 :end 15
                  regex.nfa/find p-alt "|the caterpillar"
                assert=
                  Some $ RegexMatch :text | :start 0 :end 0
                  regex.nfa/find p-start |abc
        'find-all $ %{} 'CodeEntry
          :doc "|Find all non-overlapping matches in text from left to right."
          :code $ quote $ defn find-all (pattern text)
            let
                codes $ string-to-codes text
                len $ &list:count codes
                go $ fn (search-from acc)
                  if (&> search-from len) acc $ match (find-from-codes pattern text codes search-from)
                    (:none) acc
                    (:some m)
                      let
                          next-acc $ &list:append acc m
                          end-pos $ :end m
                        if
                          &> end-pos $ :start m
                          recur end-pos next-acc
                          if (&>= end-pos len) next-acc $ recur (&+ end-pos 1) next-acc
              go 0 $ []
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |\d+
              assert= 2 $ &list:count $ find-all p |a12b345c
          :schema $ quote $ Fn CompiledPattern String
            -> $ List RegexMatch
          :tests $ []
            %{} 'TestEntry
              :name |find-all-collects-non-overlapping-and-zero-width-matches
              :code $ quote $ do
                let
                    p $ .unwrap $ compile |\d+
                    p-zero $ .unwrap $ compile |a*
                    ms $ find-all p |a12b345c
                  assert= 2 $ &list:count ms
                  assert= (RegexMatch :text |12 :start 1 :end 3) (&list:nth ms 0)
                  assert= (RegexMatch :text |345 :start 4 :end 7) (&list:nth ms 1)
                  assert= ([]) (find-all p |none)
                  assert= 3 $ &list:count $ find-all p-zero |ab
            %{} 'TestEntry
              :name |find-all-zero-length-anchors-overlap-and-unicode
              :code $ quote $ do
                let
                    p-alt $ .unwrap $ compile |cat|caterpillar
                    p-overlap $ .unwrap $ compile |ab|aba
                    p-zero $ .unwrap $ compile |a*
                    p-start $ .unwrap $ compile |^
                    p-end $ .unwrap $ compile |$
                    p-num $ .unwrap $ compile |\d+
                  assert=
                    [] (RegexMatch :text |caterpillar :start 0 :end 11) (RegexMatch :text |cat :start 12 :end 15)
                    find-all p-alt "|caterpillar cat"
                  assert=
                    [] (RegexMatch :text |aba :start 0 :end 3) (RegexMatch :text |ab :start 3 :end 5)
                    find-all p-overlap |abaab
                  assert=
                    [] (RegexMatch :text |a :start 0 :end 1) (RegexMatch :text | :start 1 :end 1) (RegexMatch :text | :start 2 :end 2)
                    find-all p-zero |ab
                  assert=
                    [] $ RegexMatch :text | :start 0 :end 0
                    find-all p-zero |
                  assert=
                    [] $ RegexMatch :text | :start 0 :end 0
                    find-all p-start |abc
                  assert=
                    [] $ RegexMatch :text | :start 3 :end 3
                    find-all p-end |abc
                  assert=
                    [] (RegexMatch :text |12 :start 2 :end 4) (RegexMatch :text |345 :start 6 :end 9)
                    find-all p-num "|你好12世界345"
        'find-first $ %{} 'CodeEntry
          :doc "|Find the first (leftmost-longest) match in text as Option<RegexMatch>. Alias for find."
          :code $ quote $ defn find-first (pattern text) (regex.nfa/find pattern text)
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |\d+
              assert=
                Some $ RegexMatch :text |42 :start 2 :end 4
                find-first p |id42x99
          :schema $ quote $ Fn CompiledPattern String
            -> $ Option RegexMatch
          :tests $ [] $ %{} 'TestEntry (:name |find-first-matches-boundaries-and-unicode)
            :code $ quote $ do
              let
                  p-num $ .unwrap $ compile |\d+
                  p-alt $ .unwrap $ compile |cat|caterpillar
                  p-zero $ .unwrap $ compile |a*
                  p-start $ .unwrap $ compile |^
                  p-end $ .unwrap $ compile |$
                assert=
                  Some $ RegexMatch :text |42 :start 2 :end 4
                  find-first p-num |id42x99
                assert= None $ find-first p-num |nodigits
                assert=
                  Some $ RegexMatch :text |caterpillar :start 4 :end 15
                  find-first p-alt "|the caterpillar"
                assert=
                  Some $ RegexMatch :text | :start 0 :end 0
                  find-first p-zero |bbb
                assert=
                  Some $ RegexMatch :text | :start 0 :end 0
                  find-first p-start |abc
                assert=
                  Some $ RegexMatch :text | :start 3 :end 3
                  find-first p-end |abc
                assert=
                  Some $ RegexMatch :text |42 :start 2 :end 4
                  find-first p-num "|你好42世界99"
        'find-from-codes $ %{} 'CodeEntry
          :doc "|Find the leftmost-longest RegexMatch starting at or after search-from."
          :code $ quote $ defn find-from-codes (pattern text codes search-from)
            let
                states $ :states pattern
                start $ :start pattern
                len $ &list:count codes
                go $ fn (pos)
                  if (&> pos len) None $ match (match-longest-from states start codes pos len)
                    (:some end-pos)
                      Some $ RegexMatch :text (&str:slice text pos end-pos) :start pos :end end-pos
                    (:none)
                      recur $ &+ pos 1
              go search-from
          :schema $ quote $ Fn CompiledPattern String (List Number) Number
            -> $ Option RegexMatch
        'full-match? $ %{} 'CodeEntry
          :doc "|Return true if the compiled NFA pattern matches the entire text string."
          :code $ quote $ defn full-match? (pattern text)
            let
                states $ :states pattern
                start $ :start pattern
                codes $ string-to-codes text
                len $ &list:count codes
                init-cl $ nfa-closure states ([] start) 0 len
                go $ fn (pos cl)
                  if (&>= pos len) (:matched cl)
                    let
                        next-seeds $ nfa-step states (:active cl) (&list:nth codes pos)
                      if
                        &= (&list:count next-seeds) 0
                        , false $ recur (&+ pos 1)
                          nfa-closure states next-seeds (&+ pos 1) len
              go 0 init-cl
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |\d+
              assert= true $ full-match? p |12345
              assert= false $ full-match? p |a123
          :schema $ quote $ Fn CompiledPattern String (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |full-match-checks-entire-input)
            :code $ quote $ do
              let
                  p $ .unwrap $ compile |[a-z]+-[0-9]+
                  p-opt $ .unwrap $ compile |colou?r
                  p-empty $ .unwrap $ compile |a*
                assert= true $ full-match? p |item-42
                assert= false $ full-match? p |pre-item-42
                assert= false $ full-match? p |item-42-post
                assert= true $ full-match? p-opt |color
                assert= true $ full-match? p-opt |colour
                assert= false $ full-match? p-opt |colouur
                assert= true $ full-match? p-empty |
                assert= true $ full-match? p-empty |aaa
        'is-anchor-ast? $ %{} 'CodeEntry
          :doc "|Return true if AST node is a start or end anchor."
          :code $ quote $ defn is-anchor-ast? (ast)
            match ast
              (:anchor-start) true
              (:anchor-end) true
              _ false
          :schema $ quote $ Fn RegexAst (-> Bool)
        'is-digit? $ %{} 'CodeEntry (:doc "|Return true if char code is ASCII digit 0-9.")
          :code $ quote $ defn is-digit? (ch)
            and (&>= ch 48) (&<= ch 57)
          :schema $ quote $ Fn Number (-> Bool)
        'is-quantifier? $ %{} 'CodeEntry (:doc "|Return true if char code is '*', '+', or '?'.")
          :code $ quote $ defn is-quantifier? (ch)
            or (&= ch 42) (&= ch 43) (&= ch 63)
          :schema $ quote $ Fn Number (-> Bool)
        'is-space? $ %{} 'CodeEntry (:doc "|Return true if char code is ASCII whitespace.")
          :code $ quote $ defn is-space? (ch)
            or (&= ch 32) (&= ch 9) (&= ch 10) (&= ch 13) (&= ch 12) (&= ch 11)
          :schema $ quote $ Fn Number (-> Bool)
        'is-word? $ %{} 'CodeEntry
          :doc "|Return true if char code is ASCII word character [0-9A-Za-z_]."
          :code $ quote $ defn is-word? (ch)
            or
              and (&>= ch 48) (&<= ch 57)
              and (&>= ch 65) (&<= ch 90)
              and (&>= ch 97) (&<= ch 122)
              &= ch 95
          :schema $ quote $ Fn Number (-> Bool)
        'make-bool-list $ %{} 'CodeEntry (:doc "|Create a list of n false booleans.")
          :code $ quote $ defn make-bool-list (n)
            let
                go $ fn (i acc)
                  if (&>= i n) acc $ recur (&+ i 1) (&list:append acc false)
              go 0 $ []
          :schema $ quote $ Fn Number
            -> $ List Bool
        'match-longest-from $ %{} 'CodeEntry
          :doc "|Find the longest match end index starting at start-pos, or None."
          :code $ quote $ defn match-longest-from (states start codes start-pos len)
            let
                init-cl $ nfa-closure states ([] start) start-pos len
                init-best $ if (:matched init-cl) (Some start-pos) None
                go $ fn (pos cl best)
                  if (&>= pos len) best $ let
                      next-seeds $ nfa-step states (:active cl) (&list:nth codes pos)
                    if
                      &= (&list:count next-seeds) 0
                      , best $ let
                          next-pos $ &+ pos 1
                          next-cl $ nfa-closure states next-seeds next-pos len
                          next-best $ if (:matched next-cl) (Some next-pos) best
                        recur next-pos next-cl next-best
              go start-pos init-cl init-best
          :schema $ quote $ Fn (List NfaState) Number (List Number) Number Number
            -> $ Option Number
        'matcher-match? $ %{} 'CodeEntry
          :doc "|Check whether char code ch satisfies a CharMatcher."
          :code $ quote $ defn matcher-match? (m ch)
            match m
              (:any-non-newline) (not= ch 10)
              (:literal code) (&= ch code)
              (:digit neg)
                if neg
                  not $ is-digit? ch
                  is-digit? ch
              (:word neg)
                if neg
                  not $ is-word? ch
                  is-word? ch
              (:space neg)
                if neg
                  not $ is-space? ch
                  is-space? ch
              (:char-class neg items)
                let
                    hit $ class-items-match? items ch
                  if neg (not hit) hit
          :schema $ quote $ Fn CharMatcher Number (-> Bool)
        'nfa-closure $ %{} 'CodeEntry
          :doc "|Compute epsilon and zero-width anchor closure of NFA states at position pos of text-len."
          :code $ quote $ defn nfa-closure (states seeds pos text-len)
            let
                n-states $ &list:count states
                init-visited $ make-bool-list n-states
                go $ fn (stack visited active matched)
                  let
                      slen $ &list:count stack
                    if (&= slen 0) (ClosureOut :active active :matched matched)
                      let
                          sid $ &list:nth stack $ &- slen 1
                          rest-stack $ &list:butlast stack
                        if (&list:nth visited sid) (recur rest-stack visited active matched)
                          let
                              next-visited $ &list:assoc visited sid true
                            match (&list:nth states sid)
                              (:match) (recur rest-stack next-visited active true)
                              (:epsilon nxt)
                                recur (&list:append rest-stack nxt) next-visited active matched
                              (:split o1 o2)
                                let
                                    st1 $ &list:append rest-stack o2
                                    st2 $ &list:append st1 o1
                                  recur st2 next-visited active matched
                              (:anchor-start nxt)
                                if (&= pos 0)
                                  recur (&list:append rest-stack nxt) next-visited active matched
                                  recur rest-stack next-visited active matched
                              (:anchor-end nxt)
                                if (&= pos text-len)
                                  recur (&list:append rest-stack nxt) next-visited active matched
                                  recur rest-stack next-visited active matched
                              (:char _ _)
                                recur rest-stack next-visited (&list:append active sid) matched
              go seeds init-visited ([]) false
          :schema $ quote $ Fn (List NfaState) (List Number) Number Number (-> ClosureOut)
        'nfa-step $ %{} 'CodeEntry
          :doc "|Advance active NFA character states by one input character code."
          :code $ quote $ defn nfa-step (states active ch)
            let
                n $ &list:count active
                go $ fn (i acc)
                  if (&>= i n) acc $ let
                      sid $ &list:nth active i
                      next-acc $ match (&list:nth states sid)
                        (:char m nxt)
                          if (matcher-match? m ch) (&list:append acc nxt) acc
                        _ acc
                    recur (&+ i 1) next-acc
              go 0 $ []
          :schema $ quote $ Fn (List NfaState) (List Number) Number
            -> $ List Number
        'parse-alt $ %{} 'CodeEntry (:doc "|Parse alternation branches separated by '|'.")
          :code $ quote $ defn parse-alt (codes pos len)
            match (parse-seq codes pos len)
              (:err msg) (Result :err msg)
              (:ok first-out)
                let
                    go $ fn (acc-ast idx)
                      if
                        and (&< idx len)
                          &= (&list:nth codes idx) 124
                        match
                          parse-seq codes (&+ idx 1) len
                          (:err msg) (Result :err msg)
                          (:ok right-out)
                            recur
                              RegexAst :alt acc-ast $ :ast right-out
                              :next-idx right-out
                        Result :ok $ ParseOut :ast acc-ast :next-idx idx
                  go (:ast first-out) (:next-idx first-out)
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Result ParseOut String
        'parse-atom $ %{} 'CodeEntry
          :doc "|Parse a single regex atom (literal, '.', anchor, escape, class, or parenthesized group)."
          :code $ quote $ defn parse-atom (codes pos len)
            let
                ch $ &list:nth codes pos
              cond
                  is-quantifier? ch
                  Result :err "|Dangling quantifier with no target atom"
                (&= ch 40)
                  match
                    parse-alt codes (&+ pos 1) len
                    (:err msg) (Result :err msg)
                    (:ok inner)
                      let
                          end-idx $ :next-idx inner
                        if
                          and (&< end-idx len)
                            &= (&list:nth codes end-idx) 41
                          Result :ok $ ParseOut :ast (:ast inner) :next-idx $ &+ end-idx 1
                          Result :err "|Unclosed group '('"
                (&= ch 91)
                  parse-char-class codes (&+ pos 1) len
                (&= ch 92)
                  parse-escape-matcher codes (&+ pos 1) len
                (&= ch 46)
                  Result :ok $ ParseOut :ast
                    RegexAst :matcher $ CharMatcher :any-non-newline
                    , :next-idx $ &+ pos 1
                (&= ch 94)
                  Result :ok $ ParseOut :ast (RegexAst :anchor-start) :next-idx $ &+ pos 1
                (&= ch 36)
                  Result :ok $ ParseOut :ast (RegexAst :anchor-end) :next-idx $ &+ pos 1
                true $ Result :ok $ ParseOut :ast
                  RegexAst :matcher $ CharMatcher :literal ch
                  , :next-idx (&+ pos 1)
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Result ParseOut String
        'parse-char-class $ %{} 'CodeEntry
          :doc "|Parse a [...] character class starting right after '['."
          :code $ quote $ defn parse-char-class (codes start len)
            if (&>= start len) (Result :err "|Unclosed character class '['")
              let
                  negated $ &= (&list:nth codes start) 94
                  init-idx $ if negated (&+ start 1) start
                  go $ fn (idx items first?)
                    if (&>= idx len) (Result :err "|Unclosed character class '['")
                      let
                          ch $ &list:nth codes idx
                        if
                          and (not first?) (&= ch 93)
                          Result :ok $ ParseOut :ast
                            RegexAst :matcher $ CharMatcher :char-class negated items
                            , :next-idx $ &+ idx 1
                          match (parse-class-atom codes idx len)
                            (:err msg) (Result :err msg)
                            (:ok left-out)
                              let
                                  after-left $ :next-idx left-out
                                match (:literal-code left-out)
                                  (:some lo)
                                    if
                                      and
                                        &< (&+ after-left 1) len
                                        &= (&list:nth codes after-left) 45
                                        not=
                                          &list:nth codes $ &+ after-left 1
                                          , 93
                                      match
                                        parse-class-atom codes (&+ after-left 1) len
                                        (:err msg) (Result :err msg)
                                        (:ok right-out)
                                          match (:literal-code right-out)
                                            (:some hi)
                                              if (&> lo hi)
                                                Result :err "|Invalid character class range: start exceeds end"
                                                recur (:next-idx right-out)
                                                  &list:append items $ CharClassItem :range lo hi
                                                  , false
                                            (:none) (Result :err "|Invalid character class range endpoint")
                                      recur after-left
                                        &list:append items $ :item left-out
                                        , false
                                  (:none)
                                    recur after-left
                                      &list:append items $ :item left-out
                                      , false
                go init-idx ([]) true
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Result ParseOut String
        'parse-class-atom $ %{} 'CodeEntry
          :doc "|Parse one literal or escape element inside a character class."
          :code $ quote $ defn parse-class-atom (codes idx len)
            let
                ch $ &list:nth codes idx
              if (&= ch 92)
                if
                  &>= (&+ idx 1) len
                  Result :err "|Trailing backslash in character class"
                  let
                      esc $ &list:nth codes $ &+ idx 1
                      nxt $ &+ idx 2
                    cond
                        &= esc 100
                        Result :ok $ ClassItemOut :item (CharClassItem :digit false) :literal-code None :next-idx nxt
                      (&= esc 68)
                        Result :ok $ ClassItemOut :item (CharClassItem :digit true) :literal-code None :next-idx nxt
                      (&= esc 119)
                        Result :ok $ ClassItemOut :item (CharClassItem :word false) :literal-code None :next-idx nxt
                      (&= esc 87)
                        Result :ok $ ClassItemOut :item (CharClassItem :word true) :literal-code None :next-idx nxt
                      (&= esc 115)
                        Result :ok $ ClassItemOut :item (CharClassItem :space false) :literal-code None :next-idx nxt
                      (&= esc 83)
                        Result :ok $ ClassItemOut :item (CharClassItem :space true) :literal-code None :next-idx nxt
                      (&= esc 110)
                        Result :ok $ ClassItemOut :item (CharClassItem :range 10 10) :literal-code (Some 10) :next-idx nxt
                      (&= esc 114)
                        Result :ok $ ClassItemOut :item (CharClassItem :range 13 13) :literal-code (Some 13) :next-idx nxt
                      (&= esc 116)
                        Result :ok $ ClassItemOut :item (CharClassItem :range 9 9) :literal-code (Some 9) :next-idx nxt
                      true $ Result :ok $ ClassItemOut :item (CharClassItem :range esc esc) :literal-code (Some esc) :next-idx nxt
                Result :ok $ ClassItemOut :item (CharClassItem :range ch ch) :literal-code (Some ch) :next-idx $ &+ idx 1
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Result ClassItemOut String
        'parse-escape-matcher $ %{} 'CodeEntry
          :doc "|Parse a backslash escape sequence outside a character class."
          :code $ quote $ defn parse-escape-matcher (codes pos len)
            if (&>= pos len) (Result :err "|Trailing backslash at end of pattern")
              let
                  ch $ &list:nth codes pos
                  m $ cond
                      &= ch 100
                      CharMatcher :digit false
                    (&= ch 68) (CharMatcher :digit true)
                    (&= ch 119) (CharMatcher :word false)
                    (&= ch 87) (CharMatcher :word true)
                    (&= ch 115) (CharMatcher :space false)
                    (&= ch 83) (CharMatcher :space true)
                    (&= ch 110) (CharMatcher :literal 10)
                    (&= ch 114) (CharMatcher :literal 13)
                    (&= ch 116) (CharMatcher :literal 9)
                    true $ CharMatcher :literal ch
                Result :ok $ ParseOut :ast (RegexAst :matcher m) :next-idx $ &+ pos 1
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Result ParseOut String
        'parse-quantified $ %{} 'CodeEntry
          :doc "|Parse a regex atom with an optional '*', '+', or '?' quantifier."
          :code $ quote $ defn parse-quantified (codes pos len)
            match (parse-atom codes pos len)
              (:err msg) (Result :err msg)
              (:ok atom-out)
                let
                    idx $ :next-idx atom-out
                    ast $ :ast atom-out
                  if
                    and (&< idx len)
                      is-quantifier? $ &list:nth codes idx
                    if (is-anchor-ast? ast) (Result :err "|Quantifier cannot follow anchor")
                      let
                          qch $ &list:nth codes idx
                          after-q $ &+ idx 1
                        if
                          and (&< after-q len)
                            is-quantifier? $ &list:nth codes after-q
                          Result :err "|Unexpected repeated quantifier"
                          let
                              wrapped $ cond
                                  &= qch 42
                                  RegexAst :star ast
                                (&= qch 43) (RegexAst :plus ast)
                                true $ RegexAst :opt ast
                            Result :ok $ ParseOut :ast wrapped :next-idx after-q
                    Result :ok atom-out
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Result ParseOut String
        'parse-regex $ %{} 'CodeEntry
          :doc "|Parse a full regex pattern string into a RegexAst."
          :code $ quote $ defn parse-regex (pattern)
            let
                codes $ string-to-codes pattern
                len $ &list:count codes
              match (parse-alt codes 0 len)
                (:err msg) (Result :err msg)
                (:ok out)
                  if
                    &< (:next-idx out) len
                    Result :err "|Unmatched closing ')'"
                    Result :ok $ :ast out
          :schema $ quote $ Fn String
            -> $ Result RegexAst String
        'parse-seq $ %{} 'CodeEntry
          :doc "|Parse a concatenation sequence until '|', ')', or end of input."
          :code $ quote $ defn parse-seq (codes pos len)
            let
                go $ fn (idx items)
                  if
                    or (&>= idx len)
                      &= (&list:nth codes idx) 124
                      &= (&list:nth codes idx) 41
                    let
                        n $ &list:count items
                        node $ cond
                            &= n 0
                            RegexAst :empty
                          (&= n 1) (&list:nth items 0)
                          true $ RegexAst :concat items
                      Result :ok $ ParseOut :ast node :next-idx idx
                    match (parse-quantified codes idx len)
                      (:err msg) (Result :err msg)
                      (:ok item-out)
                        recur (:next-idx item-out)
                          &list:append items $ :ast item-out
              go pos $ []
          :schema $ quote $ Fn (List Number) Number Number
            -> $ Result ParseOut String
        're-split $ %{} 'CodeEntry
          :doc "|Split text by all non-overlapping matches of pattern. Named re-split because `split` is a built-in Calcit proc."
          :code $ quote $ defn re-split (pattern text)
            let
                matches $ find-all pattern text
                m-count $ &list:count matches
              if (&= m-count 0) ([] text)
                let
                    t-len $ &str:count text
                    go $ fn (i cursor parts)
                      if (&>= i m-count)
                        &list:append parts $ &str:slice text cursor t-len
                        let
                            m $ &list:nth matches i
                            next-parts $ &list:append parts $ &str:slice text cursor (:start m)
                          recur (&+ i 1) (:end m) next-parts
                  go 0 0 $ []
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |[,;]+
              assert= ([] |a |b |c) (re-split p |a,b;;c)
          :schema $ quote $ Fn CompiledPattern String
            -> $ List String
          :tests $ []
            %{} 'TestEntry (:name |re-split-breaks-string-on-matches)
              :code $ quote $ do
                let
                    p $ .unwrap $ compile |[,;]+
                    p-num $ .unwrap $ compile |\d+
                  assert= ([] |a |b |c) (re-split p |a,b;;c)
                  assert= ([] | |a |) (re-split p |,a,)
                  assert= ([] |abc) (re-split p-num |abc)
                  assert= ([] |a |b |) (re-split p-num |a12b34)
            %{} 'TestEntry
              :name |re-split-zero-length-anchors-boundaries-and-unicode
              :code $ quote $ do
                let
                    p-comma $ .unwrap $ compile |,
                    p-sep $ .unwrap $ compile |[,;]+
                    p-zero $ .unwrap $ compile |a*
                    p-start $ .unwrap $ compile |^
                    p-end $ .unwrap $ compile |$
                  assert= ([] | |a |b |) (re-split p-comma |,a,b,)
                  assert= ([] | | |) (re-split p-comma |,,)
                  assert= ([] |) (re-split p-comma |)
                  assert= ([] | | |b |) (re-split p-zero |ab)
                  assert= ([] | |abc) (re-split p-start |abc)
                  assert= ([] |abc |) (re-split p-end |abc)
                  assert= ([] "|你好" "|世界" "|测试") (re-split p-sep "|你好,世界;;测试")
        're-test? $ %{} 'CodeEntry
          :doc "|Compile pattern-str and test whether it matches anywhere in text, returning Result<Bool, String>."
          :code $ quote $ defn re-test? (pattern-str text)
            match (compile pattern-str)
              (:err msg) (Result :err msg)
              (:ok compiled)
                Result :ok $ test? compiled text
          :examples $ []
            quote $ assert= (Result :ok true) (re-test? |foo|bar |bazbar)
            quote $ assert= true $ .err? (re-test? |[bad |abc)
          :schema $ quote $ Fn String String
            -> $ Result Bool String
          :tests $ [] $ %{} 'TestEntry (:name |re-test-convenience-wrapper)
            :code $ quote $ do
              assert= (Result :ok true) (re-test? |foo|bar |bazbar)
              assert= (Result :ok false) (re-test? |^foo$ |foobar)
              assert= true $ .err? $ re-test? "|(unclosed" |abc
        'replace-all $ %{} 'CodeEntry
          :doc "|Replace all non-overlapping matches of pattern in text with replacement."
          :code $ quote $ defn replace-all (pattern text replacement)
            let
                matches $ find-all pattern text
                m-count $ &list:count matches
              if (&= m-count 0) text $ let
                  t-len $ &str:count text
                  go $ fn (i cursor parts)
                    if (&>= i m-count)
                      join-string
                        &list:append parts $ &str:slice text cursor t-len
                        , |
                      let
                          m $ &list:nth matches i
                          p1 $ &list:append parts $ &str:slice text cursor (:start m)
                          p2 $ &list:append p1 replacement
                        recur (&+ i 1) (:end m) p2
                go 0 0 $ []
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |\d+
              assert= |aXbXc $ replace-all p |a12b345c |X
          :schema $ quote $ Fn CompiledPattern String String (-> String)
          :tests $ []
            %{} 'TestEntry (:name |replace-all-replaces-all-matches)
              :code $ quote $ do
                let
                    p $ .unwrap $ compile |\d+
                    p-ws $ .unwrap $ compile |\s+
                  assert= |aXbXc $ replace-all p |a12b345c |X
                  assert= |nodigits $ replace-all p |nodigits |X
                  assert= |a-b-c $ replace-all p-ws "|a   b  c" |-
            %{} 'TestEntry
              :name |replace-all-zero-length-anchors-overlap-and-unicode
              :code $ quote $ do
                let
                    p-alt $ .unwrap $ compile |cat|caterpillar
                    p-zero $ .unwrap $ compile |a*
                    p-start $ .unwrap $ compile |^
                    p-end $ .unwrap $ compile |$
                    p-num $ .unwrap $ compile |\d+
                  assert= "|dog dog" $ replace-all p-alt "|caterpillar cat" |dog
                  assert= |XXbX $ replace-all p-zero |ab |X
                  assert= |X $ replace-all p-zero | |X
                  assert= "|> abc" $ replace-all p-start |abc "|> "
                  assert= |abc! $ replace-all p-end |abc |!
                  assert= "|你好#世界#" $ replace-all p-num "|你好12世界345" |#
                  assert= | $ replace-all p-num | |X
        'replace-first $ %{} 'CodeEntry
          :doc "|Replace the first (leftmost-longest) match of pattern in text with replacement."
          :code $ quote $ defn replace-first (pattern text replacement)
            match (regex.nfa/find pattern text)
              (:none) text
              (:some m)
                let
                    t-len $ &str:count text
                    prefix $ &str:slice text 0 $ :start m
                    suffix $ &str:slice text (:end m) t-len
                  join-string ([] prefix replacement suffix) |
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |\d+
              assert= |aXb345c $ replace-first p |a12b345c |X
          :schema $ quote $ Fn CompiledPattern String String (-> String)
          :tests $ [] $ %{} 'TestEntry
            :name |replace-first-replaces-only-first-match-and-handles-edge-cases
            :code $ quote $ do
              let
                  p-num $ .unwrap $ compile |\d+
                  p-alt $ .unwrap $ compile |cat|caterpillar
                  p-zero $ .unwrap $ compile |a*
                  p-start $ .unwrap $ compile |^
                  p-end $ .unwrap $ compile |$
                assert= |aXb345c $ replace-first p-num |a12b345c |X
                assert= |nodigits $ replace-first p-num |nodigits |X
                assert= "|the dog and cat" $ replace-first p-alt "|the caterpillar and cat" |dog
                assert= |Xbb $ replace-first p-zero |bb |X
                assert= |X $ replace-first p-zero | |X
                assert= "|> abc" $ replace-first p-start |abc "|> "
                assert= |abc! $ replace-first p-end |abc |!
                assert= "|你好X世界34" $ replace-first p-num "|你好12世界34" |X
        'string-to-codes $ %{} 'CodeEntry
          :doc "|Convert a string into a list of Unicode scalar character codes."
          :code $ quote $ defn string-to-codes (s)
            let
                chars $ calcit.core/split s |
              &list:map chars $ fn (ch) (get-char-code ch)
          :schema $ quote $ Fn String
            -> $ List Number
        'test? $ %{} 'CodeEntry
          :doc "|Return true if the compiled NFA pattern matches anywhere in text, in strict O(|pattern| * |text|) linear time."
          :code $ quote $ defn test? (pattern text)
            let
                states $ :states pattern
                start $ :start pattern
                codes $ string-to-codes text
                len $ &list:count codes
                init-cl $ nfa-closure states ([] start) 0 len
                go $ fn (pos cl)
                  if (:matched cl) true $ if (&>= pos len) false $ let
                      stepped $ nfa-step states (:active cl) (&list:nth codes pos)
                      seeded $ &list:append stepped start
                      next-cl $ nfa-closure states seeded (&+ pos 1) len
                    recur (&+ pos 1) next-cl
              go 0 init-cl
          :examples $ [] $ quote
            let
                p $ .unwrap $ compile |\d+
              assert= true $ test? p |abc123def
          :schema $ quote $ Fn CompiledPattern String (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |test-linear-time-and-anchors-and-escapes)
            :code $ quote $ do
              let
                  p-digits $ .unwrap $ compile |\d+
                  p-anchored $ .unwrap $ compile |^foo|bar$
                  p-word $ .unwrap $ compile |^\w+\s+\w+$
                  p-neg $ .unwrap $ compile |^\D+\W+\S+$
                  p-dot $ .unwrap $ compile |a.c
                  p-redos $ .unwrap $ compile "|(a+)+b"
                  p-class $ .unwrap $ compile |^[^0-9]+[a-f]+$
                assert= true $ test? p-digits |abc123def
                assert= false $ test? p-digits |abcdef
                assert= true $ test? p-anchored |foobar
                assert= true $ test? p-anchored |xyzbar
                assert= false $ test? p-anchored |xfooy
                assert= true $ test? p-word "|hello world"
                assert= false $ test? p-word |hello-world
                assert= true $ test? p-neg |abc-!xyz
                assert= true $ test? p-dot |axc
                assert= false $ test? p-dot |ac
                assert= true $ test? p-class |xyzabcf
                assert= false $ test? p-class |123abc
                assert= false $ test? p-redos |aaaaaaaaaaaaaaaaaaaaaaaaaaaaaac
                assert= true $ test? p-redos |aaaaaaaaaaaaaaaaaaaaaaaaaaaaaab
      :ns $ %{} 'NsEntry
        :doc "|100% pure Static Core linear-time Thompson NFA regex compiler and matcher (Native, JS, and WASM/WASI)."
        :code $ quote $ ns regex.nfa
    'regex.test $ %{} 'FileEntry
      :defs $ {}
        'check-equal $ %{} 'CodeEntry
          :code $ quote $ defn check-equal (expected actual)
            assert |values-should-equal $ &= expected actual
          :schema $ quote $ Fn T T (-> Unit) (:generics T)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! () (println "|%%%% test for regex") (println "|Test regular expression")
            check-equal true $ re-matches |2 |\d
            check-equal true $ re-matches |23 |\d+
            check-equal false $ re-matches |a |\d
            check-equal |4 $ re-find |a4 |\d
            check-equal 1 $ re-find-index |a1 |\d
            check-equal -1 $ re-find-index |aa |\d
            check-equal ([] |1 |2 |3) (re-find-all |123 |\d)
            check-equal ([] |123) (re-find-all |123 |\d+)
            check-equal ([] |1 |2 |3) (re-find-all |1a2a3 |\d+)
            check-equal ([] |1 |2 |34) (re-find-all |1a2a34 |\d+)
            check-equal |1abXcX3 $ re-replace-all |1ab22c333 |\d{2} |X
            check-equal ([] |1ab |c |3) (re-split |1ab22c333 |\d{2})
            println "|%%% test variable holding regex"
            let
                pattern $ re-pattern |\d+
              println "|Pattern is:" pattern
              check-equal true $ re-matches |2 pattern
              check-equal true $ re-matches |23 pattern
              check-equal false $ re-matches |qq pattern
              check-equal |22 $ re-find |q22 pattern
              check-equal ([] |1 |2 |3) (re-find-all |1q2q3 pattern)
              check-equal |XabXcX $ re-replace-all |1ab22c333 pattern |X
              println "|Regex tests passed"
            let
                compiled $ compile! |\d+
              check-equal true $ .matches? compiled |a4
              check-equal (Some |4) (.find compiled |a4)
              check-equal None $ .find compiled |abc
              check-equal (Some 1) (.find-index compiled |a4)
              check-equal ([] |1 |2) (.find-all compiled |a1b2)
              check-equal ([] |a |b |) (.split compiled |a1b2)
              check-equal |aXbX $ .replace-all compiled |a1b2 |X
              check-equal |\d+ $ .source compiled
              println |Compiled-regex-methods-passed
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns regex.test $ :require
          regex.core :refer $ re-matches re-find-index re-find re-find-all re-split re-replace-all re-pattern compile compile!
          regex.$meta :refer $ calcit-dirname calcit-filename
    'regex.util $ %{} 'FileEntry
      :defs $ {}
        'get-dylib-ext $ %{} 'CodeEntry
          :code $ quote $ defmacro get-dylib-ext ()
            match (&get-os) (:macos |.dylib) (:windows |.dll) (_ |.so)
          :ffi $ {} $ :features (#{} :js-ffi)
          :schema $ quote $ Macro
            -> $ Expr String
            :capabilities :platform-read
        'get-dylib-path $ %{} 'CodeEntry
          :code $ quote $ defn get-dylib-path (p)
            str (or-current-path calcit-dirname) p $ get-dylib-ext
          :ffi $ {} $ :features (#{} :js-ffi)
          :schema $ quote $ Fn String (-> String)
        'or-current-path $ %{} 'CodeEntry
          :code $ quote $ defn or-current-path (p)
            if (blank? p) |. p
          :ffi $ {} $ :features (#{} :js-ffi)
          :schema $ quote $ Fn String (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns regex.util $ :require
          regex.$meta :refer $ calcit-dirname calcit-filename
    'regex.wit $ %{} 'FileEntry
      :defs $ {}
        'find-all $ %{} 'CodeEntry
          :doc "|Find all non-overlapping matches of `pattern` in `text` via the portable WASI Component."
          :code $ quote $ defwasm-import find-all (pattern text) |calcit:regex/ops@0.1.0 |find-all
          :schema $ quote $ Fn String String
            -> $ Result (List String) String
        'find-first $ %{} 'CodeEntry
          :doc "|Find the first match of `pattern` in `text` via the portable WASI Component, returning None when unmatched."
          :code $ quote $ defwasm-import find-first (pattern text) |calcit:regex/ops@0.1.0 |find-first
          :schema $ quote $ Fn String String
            -> $ Result (Option String) String
        'is-match $ %{} 'CodeEntry
          :doc "|Check whether `pattern` matches anywhere in `text` via the portable WASI Component."
          :code $ quote $ defwasm-import is-match (pattern text) |calcit:regex/ops@0.1.0 |is-match
          :schema $ quote $ Fn String String
            -> $ Result Bool String
        'replace-all $ %{} 'CodeEntry
          :doc "|Replace all non-overlapping matches of `pattern` in `text` with `replacement` via the portable WASI Component."
          :code $ quote $ defwasm-import replace-all (pattern text replacement) |calcit:regex/ops@0.1.0 |replace-all
          :schema $ quote $ Fn String String String
            -> $ Result String String
        'split-all $ %{} 'CodeEntry
          :doc "|Split `text` by all non-overlapping matches of `pattern` via the portable WASI Component."
          :code $ quote $ defwasm-import split-all (pattern text) |calcit:regex/ops@0.1.0 |split-all
          :schema $ quote $ Fn String String
            -> $ Result (List String) String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns regex.wit
