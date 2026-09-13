;;; feed.el -*- lexical-binding: t; -*-

(global-set-key (kbd "C-c e") #'elfeed)
(setq elfeed-feeds
      '("https://blog.gzti.me/atom.xml"
        "https://antfu.me/feed.xml"
        "https://www.joshwcomeau.com/rss.xml"))
