{-# LANGUAGE OverloadedStrings #-}
module Main (main) where

import Hakyll
import Site.Config
import Site.Feed (compileFeed)
import Site.Posts (compilePost, postContext)
import Site.Writings (compileWritings)
import Text.Pandoc (Block (Header))
import Text.Pandoc.Walk (walk)

main :: IO ()
main = hakyllWith config $ do
    match ("images/**" .||. "pdfs/**" .||. "fonts/**" .||. "js/**") $ do
        route idRoute
        compile copyFileCompiler

    match "css/**.css" $ do
        route idRoute
        compile compressCssCompiler

    match staticPages $ do
        route $ setExtension "html"
        compile $ pandocCompilerWithTransform
            defaultHakyllReaderOptions defaultHakyllWriterOptions (walk demotePageHeading)
            >>= loadAndApplyTemplate "templates/default.html" siteContext
            >>= relativizeUrls

    match postPattern $ do
        route $ setExtension "html"
        compile compilePost

    match (fromList [publicWritingsId]) $ compile getResourceLBS

    create ["writings.html"] $ do
        route idRoute
        compile compileWritings

    create ["rss.xml"] $ do
        route idRoute
        compile compileFeed

    -- Preserve the original archive URL for existing links and bookmarks.
    create ["archive.html"] $ do
        route idRoute
        compile $ do
            posts <- recentFirst =<< loadAll postPattern
            let context =
                    listField "posts" postContext (return posts) <>
                    constField "title" "Archives" <>
                    siteContext
            makeItem ""
                >>= loadAndApplyTemplate "templates/archive.html" context
                >>= loadAndApplyTemplate "templates/default.html" context
                >>= relativizeUrls

    match "index.html" $ do
        route idRoute
        compile $ do
            let context = constField "title" "Home" <> siteContext
            getResourceBody
                >>= applyAsTemplate context
                >>= loadAndApplyTemplate "templates/home.html" context
                >>= relativizeUrls

    match "templates/**" $ compile templateCompiler

    create ["sitemap.xml"] $ do
        route idRoute
        compile $ do
            posts <- loadAll postPattern
            pages <- loadAll (staticPages .||. "writings.html")
            let context = listField "pages" siteContext (return (posts ++ pages)) <> siteContext
            makeItem ""
                >>= loadAndApplyTemplate "templates/sitemap.xml" context

demotePageHeading :: Block -> Block
demotePageHeading (Header 1 attributes title) = Header 2 attributes title
demotePageHeading block = block
