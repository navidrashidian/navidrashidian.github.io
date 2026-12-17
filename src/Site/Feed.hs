{-# LANGUAGE OverloadedStrings #-}
module Site.Feed (compileFeed) where

import Data.List (sortOn)
import Data.Maybe (isJust)
import Data.Ord (Down (..))
import Data.Time (UTCTime (..), defaultTimeLocale, formatTime)
import Hakyll
import Network.URI (parseURI, parseURIReference, relativeTo)
import Site.Config (postPattern, siteContext, siteName, siteRoot)
import Site.Posts (postSnapshot)
import Site.Writings (PublicWriting (..), loadPublicWritings)

data FeedEntry = FeedEntry
    { entryTitle       :: String
    , entryUrl         :: String
    , entryPublication :: String
    , entryDate        :: Maybe UTCTime
    , entryDescription :: String
    }

compileFeed :: Compiler (Item String)
compileFeed = do
    posts <- loadAllSnapshots postPattern postSnapshot
    publicWritings <- loadPublicWritings
    localEntries <- mapM postEntry posts
    let entries = sortOn (Down . entryDate . itemBody)
            (localEntries ++ map publicEntry publicWritings)
        latest = case entries of
            [] -> Nothing
            entry : _ -> entryDate (itemBody entry)
        context =
            listField "entries" entryContext (return entries) <>
            boolField "hasLastBuildDate" (const (isJust latest)) <>
            constField "lastBuildDate" (maybe "" feedDate latest) <>
            siteContext
    makeItem ""
        >>= loadAndApplyTemplate "templates/rss.xml" context
        >>= validateXMLFeed

postEntry :: Item String -> Compiler (Item FeedEntry)
postEntry post = do
    let identifier = itemIdentifier post
    title <- getMetadataField' identifier "title"
    url <- getRoute identifier >>= maybe
        (fail $ "No route for RSS post: " ++ show identifier)
        (return . (siteRoot ++) . toUrl)
    date <- getItemUTC defaultTimeLocale identifier
    let description = absoluteUrls url (itemBody post)
    return $ fmap (const (FeedEntry title url "Commonplace" (Just date) description)) post

publicEntry :: Item PublicWriting -> Item FeedEntry
publicEntry = fmap $ \writing ->
    let summary = case writingDescription writing of
            "" -> ""
            text -> "<p>" ++ escapeHtml text ++ "</p>"
        description = summary ++ "<p>Published in " ++
            escapeHtml (writingPublication writing) ++ ".</p>"
    in FeedEntry (writingTitle writing) (writingUrl writing)
        (writingPublication writing) (fmap (`UTCTime` 0) (writingDate writing))
        description

entryContext :: Context FeedEntry
entryContext =
    constField "siteName" (escapeHtml siteName) <>
    field "title" (return . escapeHtml . entryTitle . itemBody) <>
    field "url" (return . escapeHtml . entryUrl . itemBody) <>
    field "publication" (return . escapeHtml . entryPublication . itemBody) <>
    field "description" (return . escapeHtml . entryDescription . itemBody) <>
    boolField "hasDate" (isJust . entryDate . itemBody) <>
    field "published" (return . maybe "" feedDate . entryDate . itemBody)

feedDate :: UTCTime -> String
feedDate = formatTime defaultTimeLocale "%a, %d %b %Y %H:%M:%S +0000"

absoluteUrls :: String -> String -> String
absoluteUrls base html = case parseURI base of
    Nothing -> html
    Just baseUri -> withUrls (resolve baseUri) html
  where
    resolve baseUri url = case parseURIReference url of
        Nothing -> url
        Just uri -> show (uri `relativeTo` baseUri)
