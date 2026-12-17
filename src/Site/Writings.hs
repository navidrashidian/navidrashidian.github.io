{-# LANGUAGE OverloadedStrings #-}
module Site.Writings
    ( PublicWriting (..)
    , compileWritings
    , loadPublicWritings
    ) where

import Data.Aeson (FromJSON (..), (.:), (.:?), (.!=), eitherDecode, withObject)
import Data.Time (Day)
import Hakyll
import Site.Config (postPattern, publicWritingsId, siteContext)
import Site.Posts (postContext)

data PublicWriting = PublicWriting
    { writingTitle       :: String
    , writingUrl         :: String
    , writingPublication :: String
    , writingDate        :: Maybe Day
    , writingDescription :: String
    }

instance FromJSON PublicWriting where
    parseJSON = withObject "public writing" $ \entry ->
        PublicWriting
            <$> entry .: "title"
            <*> entry .: "url"
            <*> entry .: "publication"
            <*> entry .:? "date"
            <*> entry .:? "description" .!= ""

loadPublicWritings :: Compiler [Item PublicWriting]
loadPublicWritings = do
    source <- loadBody publicWritingsId
    case eitherDecode source of
        Left message -> fail $ "Invalid " ++ toFilePath publicWritingsId ++ ": " ++ message
        Right writings -> mapM makeItem writings

compileWritings :: Compiler (Item String)
compileWritings = do
    posts <- recentFirst =<< loadAll postPattern
    publicWritings <- loadPublicWritings
    let context =
            boolField "hasPosts" (const (not (null posts))) <>
            boolField "hasPublicWritings" (const (not (null publicWritings))) <>
            listField "posts" postContext (return posts) <>
            listField "publicWritings" publicWritingContext (return publicWritings) <>
            constField "title" "Writings" <>
            siteContext
    makeItem ""
        >>= loadAndApplyTemplate "templates/writings.html" context
        >>= loadAndApplyTemplate "templates/default.html" context
        >>= relativizeUrls

publicWritingContext :: Context PublicWriting
publicWritingContext =
    field "title" (return . escapeHtml . writingTitle . itemBody) <>
    field "url" (return . escapeHtml . writingUrl . itemBody) <>
    field "publication" (return . escapeHtml . writingPublication . itemBody)
