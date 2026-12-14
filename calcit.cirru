
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |phlox/
      :type-slots $ {}
  :files $ {}
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |env $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |https://cos-sh.tiye.me/Memkits/in-time/) (:title "|In time") (:icon |http://cdn.tiye.me/logo/memkits.png) (:storage-key |in-time)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.container $ %{} 'FileEntry
      :defs $ {}
        'a-day $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def a-day (* 1000 3600 24)
          :examples $ []
          :schema $ quote Number
        'a-year $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def a-year (* a-day 365.2425)
          :examples $ []
          :schema $ quote Number
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                states $ :states store
                state $ match (get states :data)
                  (:some raw) (schema/normalize-range raw)
                  (:none)
                    schema/RangeState :from
                      - now-time $ * 1000 a-year
                      , :to now-time
                current-records $ -> db $ filter
                  fn (record)
                    and
                      < (:from record) (:to state)
                      > (:to record) (:from state)
              container
                {} $ :position $ []
                  negate $ * 0.5 $ decode-map-as (browser/viewportWidth) 'Number
                  negate $ * 0.5 $ decode-map-as (browser/viewportHeight) 'Number
                comp-records
                  let
                      record-states $ >> states :records
                    match (get record-states :data)
                      (:some raw) (schema/normalize-selection raw)
                      (:none) (schema/SelectionState :selected None)
                  , current-records (:from state) (:to state)
                comp-controls states state
          :examples $ []
          :schema $ quote $ Fn schema/Store (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-controls $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-controls (states state)
            container
              {} $ :position $ [] 20
                -
                  decode-map-as (browser/viewportHeight) 'Number
                  , 100
              text $ {}
                :text $ format-time $ :from state
                :position $ [] 80 20
                :style $ {}
                  :fill $ hslx 0 0 100
                  :font-size 14
              text $ {}
                :text $ format-time $ :to state
                :position $ [] 180 20
                :style $ {}
                  :fill $ hslx 0 0 100
                  :font-size 14
              comp-slider (>> states :from)
                {} (:title |From)
                  :value $ :from state
                  :unit $ * a-day 1000
                  :round? true
                  :max $ :to state
                  :position $ [] 80 60
                  :on-change $ on-fn $ fn (v d!)
                    match (phlox-util/val->number v)
                      (:some n)
                        d! :timeline-state $ {} (:from n)
                          :to $ :to state
                      (:none) &unit
              comp-slider (>> states :to)
                {} (:title |To)
                  :value $ :to state
                  :unit $ * a-day 1000
                  :round? true
                  :max now-time
                  :position $ [] 240 60
                  :on-change $ on-fn $ fn (v d!)
                    match (phlox-util/val->number v)
                      (:some n)
                        d! :timeline-state $ {}
                          :from $ :from state
                          :to n
                      (:none) &unit
          :examples $ []
          :schema $ quote $ Fn (Map PhloxChildKey PhloxPropValue) schema/RangeState (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-records $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-records (state current-records from to)
            let
                whole-width $ -
                  decode-map-as (browser/viewportWidth) 'Number
                  , 80
              container
                {} $ :position $ [] 60 28
                path-graphics ([] 0 0)
                  []
                    PathOp :line-style (hslx 0 0 20) 1 1
                    PathOp :move-to $ [] 0 0
                    PathOp :line-to $ [] 0 400
                    PathOp :move-to $ [] whole-width 0
                    PathOp :line-to $ [] whole-width 400
                create-list :container ({})
                  -> current-records (.sort-by :from)
                    map-indexed $ fn (idx record)
                      let
                          y $ * 12 idx
                          t1 $ :from record
                          t2 $ :to record
                          x1 $ &max 0 $ * whole-width
                            / (- t1 from) (- to from)
                          x2 $ * whole-width $ &min 1
                            / (- t2 from) (- to from)
                          selected? $ match (:selected state)
                            (:some selected)
                              = (:name record) selected
                            (:none) false
                        child-pair idx $ create-list :container ({})
                          .concat
                            if selected?
                              [] $ child-pair 0 $ rect
                                {}
                                  :position $ [] (- x1 100) (+ 6 y)
                                  :size $ [] 600 2
                                  :fill $ hslx 0 0 10
                              []
                            []
                              child-pair 1 $ rect $ {}
                                :position $ [] x1 y
                                :size $ [] (- x2 x1)
                                  match (:kind record) (:person 10) (:dynasty 12) (_ 8)
                                :fill $ match (:kind record)
                                  :person $ hslx 200 80 30
                                  :dynasty $ hslx 100 80 30
                                  _ $ hslx 0 0 40
                                :on $ {} $ :pointertap
                                  on-fn $ fn (e d!)
                                    println $ assoc state :selected $ Some (:name record)
                                    d! :timeline-state $ {} $ :selected (:name record)
                                    , &unit
                              child-pair 2 $ text $ {}
                                :text $ str (:name record) "| " (format-time t1) |~ $ format-time t2
                                :position $ [] (- x1 20) (+ y 1)
                                :style $ {}
                                  :fill $ hslx 0 0 70
                                  :font-size 8
          :examples $ []
          :schema $ quote $ Fn schema/SelectionState (List schema/TimeRecord) Number Number (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def db
            map
              :times $ match
                try-parse-cirru-edn-as (inline |data/times.cirru) app.schema/TimelineSource
                (:ok timeline) timeline
                (:err message) (raise message)
              fn (record)
                schema/TimeRecord :name (:name record) :kind (:kind record) :from
                  time->number $ :from record
                  , :to $ time->number $ :to record
          :examples $ []
          :schema $ quote $ List schema/TimeRecord
        'format-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-time (x)
            decode-map-as (browser/formatDate x) 'String
          :examples $ []
          :schema $ quote $ Fn Number (-> String) (:features :js-ffi)
        'inline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro inline (path)
            read-file $ decode-map-as path 'String
          :examples $ []
          :schema $ quote $ Macro (Expr String)
            -> $ Expr String
            :capabilities :fs-read
        'now-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def now-time (read-now)
          :examples $ []
          :schema $ quote Number
        'read-now $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-now ()
            decode-map-as (browser/now) 'Number
          :examples $ []
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'time->number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn time->number (x)
            decode-map-as (browser/dateToNumber x) 'Number
          :examples $ []
          :schema $ quote $ Fn String (-> Number) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.container
          :require
            phlox.core :refer $ defcomp >> hslx rect text container path-graphics create-list child-pair on-fn
            phlox.schema :refer $ PathOp PhloxChildKey PhloxPropValue
            phlox.comp.slider :refer $ comp-slider
            app.schema :as schema
            |../entry/browser.mjs :as browser
            phlox.util :as phlox-util
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store schema/store
          :examples $ []
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when
              and dev? $ match op
                (:states _ _) false
                (:timeline-state _) false
                _ true
              println |dispatch! op
            reset! *store $ updater @*store op
              decode-map-as (shortid/generate) String
              decode-map-as (js/Date.now) Number
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'dispatch-phlox! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-phlox! (op)
            match op
              (:states cursor data-opt)
                match data-opt
                  (:some data)
                    dispatch! $ app.schema/Op :states cursor data
                  (:none) &unit
              (:op op-tag data-opt)
                match op-tag
                  :add-x $ dispatch! $ app.schema/Op :add-x
                  :tab $ match data-opt
                    (:some data)
                      match (phlox-util/val->tag data)
                        (:some tab)
                          dispatch! $ app.schema/Op :tab tab
                        (:none) (raise |Expected-Tag)
                    (:none) (raise |Expected-Tag)
                  :timeline-state $ match data-opt
                    (:some data)
                      match (phlox-util/val->map data)
                        (:some m)
                          if (contains? m :selected)
                            dispatch! $ app.schema/Op :timeline-state $ app.schema/normalize-selection m
                            dispatch! $ app.schema/Op :timeline-state $ app.schema/normalize-range m
                        (:none) (raise |Expected-TimelineState)
                    (:none) (raise |Expected-TimelineState)
                  :hydrate-storage $ match data-opt
                    (:some data)
                      match (phlox-util/val->map data)
                        (:some m)
                          let
                              tab $ .unwrap-or (phlox-util/prop-tag m :tab) (:tab @*store)
                              x $ .unwrap-or (phlox-util/prop-number m :x) (:x @*store)
                              states $ .unwrap-or (phlox-util/prop-map m :states) (:states @*store)
                            dispatch! $ app.schema/Op :hydrate-storage $ app.schema/Store :tab tab :x x :states states
                        (:none) (raise |Expected-Store)
                    (:none) (raise |Expected-Store)
                  _ $ raise |Unknown-operation
          :examples $ []
          :schema $ quote $ Fn phlox-schema/PhloxOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            let
                when-fonts-ready! $ js-cast whenFontsReady $ Fn
                  Fn (-> Unit) (:features :io :js-ffi :state)
                  -> Unit
                watch-viewport! $ js-cast watchViewport $ Fn
                  Fn (-> Unit) (:features :io :js-ffi :state)
                  -> Unit
              when-fonts-ready! $ fn ()
                hint-fn $ Fn (-> Unit) (:features :io :js-ffi :state)
                render-app!
                watch-viewport! on-viewport-change!
            add-watch! *store :change $ fn (s p)
              hint-fn $ Fn schema/Store schema/Store $ -> Unit
              render-app!
            println "|App Started"
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-viewport-change! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-viewport-change! () (clear-phlox-caches!) (render-app!) &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated") (clear-phlox-caches!) (remove-watch! *store :change)
            add-watch! *store :change $ fn (s p)
              hint-fn $ Fn schema/Store schema/Store $ -> Unit
              render-app!
            let
                watch-viewport! $ js-cast watchViewport $ Fn
                  Fn (-> Unit) (:features :io :js-ffi :state)
                  -> Unit
              watch-viewport! on-viewport-change!
            render! (comp-container @*store) dispatch-phlox! $ {} $ :swap? true
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! (comp-container @*store) dispatch-phlox! $ {}
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require (|shortid :as shortid)
            phlox.core :refer $ render! clear-phlox-caches!
            app.container :refer $ comp-container
            app.schema :as schema
            app.config :refer $ dev?
            app.updater :refer $ updater
            |../entry/browser.mjs :refer $ whenFontsReady watchViewport
            phlox.schema :as phlox-schema
            phlox.util :as phlox-util
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'CursorKey $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion CursorKey Tag String Number
          :examples $ []
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op (:add-x) (:tab Tag)
            :states (List phlox.schema/PhloxChildKey) phlox.schema/PhloxPropValue
            :timeline-state TimelineState
            :hydrate-storage Store
          :examples $ []
          :schema $ quote EnumDef
        'RangeState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RangeState (:from Number) (:to Number)
          :examples $ []
          :schema $ quote StructDef
        'RawTimeRecord $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RawTimeRecord (:name String) (:kind Tag) (:from String) (:to String)
          :examples $ []
          :schema $ quote StructDef
        'SelectionState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SelectionState
            :selected $ Option String
          :examples $ []
          :schema $ quote StructDef
        'SliderState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SliderState (:dragging? Bool) (:v0 Number) (:x0 Number)
          :examples $ []
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store (:tab Tag) (:x Number)
            :states $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
          :examples $ []
          :schema $ quote StructDef
        'TimeRecord $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct TimeRecord (:name String) (:kind Tag) (:from Number) (:to Number)
          :examples $ []
          :schema $ quote StructDef
        'TimelineSource $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct TimelineSource
            :times $ List app.schema/RawTimeRecord
          :examples $ []
          :schema $ quote StructDef
        'TimelineState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion TimelineState RangeState SelectionState
          :examples $ []
          :schema $ quote UnionDef
        'normalize-range $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-range (raw)
            match (try-struct->map raw)
              (:some _)
                struct-match raw (RangeState value value)
                  _ _ $ raise |Expected-RangeState
              (:none)
                decode-map-as raw $ quote app.schema/RangeState
          :examples $ []
          :schema $ quote $ Fn Input (-> RangeState) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-and-nominal)
            :code $ quote $ let
                expected-range $ RangeState :from 3 :to 8
                rejected? $ ref false
              assert= expected-range $ normalize-range expected-range
              assert= expected-range $ normalize-range $ {} (:from 3) (:to 8)
              try
                normalize-range $ SelectionState :selected None
                fn (_) (reset! rejected? true)
              assert= @rejected? true
            :tags $ #{} :unit
        'normalize-selection $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-selection (raw)
            match (try-struct->map raw)
              (:some _)
                struct-match raw (SelectionState value value)
                  _ _ $ raise |Expected-SelectionState
              (:none)
                let
                    data $ decode-map-as raw $ Map Tag Dynamic
                  SelectionState :selected $ match (get data :selected)
                    (:none) None
                    (:some selected)
                      if (nil? selected) None $ Some $ decode-map-as selected String
          :examples $ []
          :schema $ quote $ Fn Input (-> SelectionState) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-and-nominal)
            :code $ quote $ let
                selected $ SelectionState :selected $ Some |sample
                empty-state $ SelectionState :selected None
                rejected? $ ref false
              assert= selected $ normalize-selection selected
              assert= selected $ normalize-selection $ {} (:selected |sample)
              assert= empty-state $ normalize-selection $ {} (:selected nil)
              try
                normalize-selection $ RangeState :from 3 :to 8
                fn (_) (reset! rejected? true)
              assert= @rejected? true
            :tags $ #{} :unit
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :tab :drafts :x 0 :states $ {}
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:add-x)
                let
                    x $ :x store
                  assoc store :x $ if (> x 10) 0 $ + x 1
              (:tab tab) (assoc store :tab tab)
              (:states cursor data)
                assoc store :states $ phlox-cursor/assoc-state-path (:states store) (conj cursor :data) data
              (:timeline-state state)
                match state
                  (app.schema/RangeState s)
                    assoc store :states $ phlox-cursor/assoc-state-path (:states store) ([] :data)
                      {}
                        :from $ :from s
                        :to $ :to s
                  (app.schema/SelectionState s)
                    let
                        payload $ match (:selected s)
                          (:some name)
                            {} $ :selected name
                          (:none) ({})
                      assoc store :states $ phlox-cursor/assoc-state-path (:states store) ([] :records :data) payload
              (:hydrate-storage data) data
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |timeline-state-and-states-roundtrip)
            :code $ quote $ let
                s1 $ updater app.schema/store
                  app.schema/Op :timeline-state $ app.schema/RangeState :from 10 :to 20
                  , |op-1 1
                s2 $ updater s1
                  app.schema/Op :timeline-state $ app.schema/SelectionState :selected $ Some |Ada
                  , |op-2 2
                s3 $ updater s2
                  app.schema/Op :states ([] :from)
                    {} (:dragging? true) (:v0 10) (:x0 100)
                  , |op-3 3
                states $ :states s3
                range-state $ app.schema/normalize-range $ .unwrap (get states :data)
                records-map $ .unwrap $ phlox-util/val->map
                  .unwrap $ get states :records
                sel-state $ app.schema/normalize-selection $ .unwrap (get records-map :data)
                from-map $ .unwrap $ phlox-util/val->map
                  .unwrap $ get states :from
                from-data $ .unwrap $ phlox-util/val->map
                  .unwrap $ get from-map :data
              assert= (app.schema/RangeState :from 10 :to 20) range-state
              assert=
                app.schema/SelectionState :selected $ Some |Ada
                , sel-state
              assert= (Some true) (get from-data :dragging?)
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (phlox.cursor :as phlox-cursor) (phlox.util :as phlox-util)
