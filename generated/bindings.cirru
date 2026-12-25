{}
  :about "|Machine-generated Snapshot by calcit-bindgen import-wit for calcit:regex/ops@0.1.0. Do not edit directly."
  :package |regex
  :entries $ {} $ :default
    {} (:description "|Typed Calcit Snapshot bindings for calcit:regex/ops@0.1.0.")
      :init-fn 'regex.wit/main!
      :mode :native
      :reload-fn 'regex.wit/reload!
      :feature-policy $ {}
      :modules $ []
      :type-slots $ {}
  :files $ {} $ 'regex.wit
    %{} 'FileEntry
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns regex.wit
      :defs $ {}
        'find-all $ %{} 'CodeEntry (:doc "|Find all non-overlapping matches of `pattern` in `text`.")
          :code $ quote $ defwasm-import find-all (pattern text) |calcit:regex/ops@0.1.0 |find-all
          :examples $ []
          :schema $ quote $ Fn String String (-> (Result (List String) String))
        'find-first $ %{} 'CodeEntry (:doc "|Find the first match of `pattern` in `text`, returning `none` when unmatched.")
          :code $ quote $ defwasm-import find-first (pattern text) |calcit:regex/ops@0.1.0 |find-first
          :examples $ []
          :schema $ quote $ Fn String String (-> (Result (Option String) String))
        'is-match $ %{} 'CodeEntry (:doc "|Check whether `pattern` matches anywhere in `text`.")
          :code $ quote $ defwasm-import is-match (pattern text) |calcit:regex/ops@0.1.0 |is-match
          :examples $ []
          :schema $ quote $ Fn String String (-> (Result Bool String))
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () 0
          :examples $ []
          :schema $ quote $ Fn (-> Number)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () 0
          :examples $ []
          :schema $ quote $ Fn (-> Number)
        'replace-all $ %{} 'CodeEntry (:doc "|Replace all non-overlapping matches of `pattern` in `text` with `replacement`.")
          :code $ quote $ defwasm-import replace-all (pattern text replacement) |calcit:regex/ops@0.1.0 |replace-all
          :examples $ []
          :schema $ quote $ Fn String String String (-> (Result String String))
        'split-all $ %{} 'CodeEntry (:doc "|Split `text` by all non-overlapping matches of `pattern`.")
          :code $ quote $ defwasm-import split-all (pattern text) |calcit:regex/ops@0.1.0 |split-all
          :examples $ []
          :schema $ quote $ Fn String String (-> (Result (List String) String))
