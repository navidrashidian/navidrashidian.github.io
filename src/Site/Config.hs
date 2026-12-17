{-# LANGUAGE OverloadedStrings #-}
module Site.Config
    ( config
    , postPattern
    , publicWritingsId
    , siteContext
    , siteName
    , siteRoot
    , staticPages
    ) where

import Hakyll

config :: Configuration
config = defaultConfiguration { destinationDirectory = "docs" }

siteRoot :: String
siteRoot = "https://navidrashidian.com"

siteName :: String
siteName = "Navid Rashidian"

siteContext :: Context String
siteContext =
    constField "siteName" (escapeHtml siteName) <>
    constField "root" siteRoot <>
    defaultContext

postPattern :: Pattern
postPattern = "posts/**.markdown" .||. "posts/**.md" .||. "posts/**.rst"

staticPages :: Pattern
staticPages = fromList ["misc.rst", "research.rst"]

publicWritingsId :: Identifier
publicWritingsId = "data/public-writings.json"
