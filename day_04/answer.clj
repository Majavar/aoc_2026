(require '[clojure.string :as str])

(defn apply-filter [f s]
    (loop [h []
           [n & t :as f] (seq f)
           [c & e :as s] (seq s)]
          (cond
            (nil? n) (recur [] h s)
            (nil? c) (concat h f)
            (or (= n \?) (= n c)) (recur (conj h c) t e)
            (= c \?) (recur (conj h n) t e)
            :else nil)))

(defn is_valid? [n line]
    (loop [f (repeat n \?)
           w (partition-all n line)]
        (if-let [[h & t] (seq w)]
            (if-let [r (apply-filter f h)]
                (recur r t)
                false
            )
            true)))

(defn score [line] (first (filter #(is_valid? % line) (iterate inc 1))))

(defn -main [& args]
    (println "Part 1: " (reduce + (map score (-> args first (or "input") slurp (str/split #"\n")))))
    (println "Part 2: " (-> args second (or "input") slurp (str/replace #"\n" "") score))
)

(apply -main *command-line-args*)
