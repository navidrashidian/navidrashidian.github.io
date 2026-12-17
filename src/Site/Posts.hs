{-# LANGUAGE OverloadedStrings #-}
module Site.Posts (compilePost, postContext, postSnapshot) where

import qualified Data.Text as T
import Hakyll
import Site.Config (siteContext)
import Text.Pandoc (Block (Header), Inline (Note), Pandoc)
import Text.Pandoc.Options (HTMLMathMethod (MathML), WriterOptions (writerHTMLMathMethod))
import Text.Pandoc.Shared (stringify)
import Text.Pandoc.Walk (query, walk)

postSnapshot :: String
postSnapshot = "content"

postContext :: Context String
postContext =
    boolField "isPost" (const True) <>
    dateField "date" "%B %e, %Y" <>
    siteContext

compilePost :: Compiler (Item String)
compilePost = do
    document <- readPandocWith defaultHakyllReaderOptions =<< getResourceBody
    let toc = tableOfContents (itemBody document)
        context =
            constField "toc" toc <>
            boolField "hasSections" (const (not (null toc))) <>
            boolField "hasFootnotes" (const (hasFootnotes (itemBody document))) <>
            postContext
        content = writePandocWith
            (defaultHakyllWriterOptions { writerHTMLMathMethod = MathML })
            document
    saveSnapshot postSnapshot content
        >>= loadAndApplyTemplate "templates/post.html" context
        >>= loadAndApplyTemplate "templates/default.html" context
        >>= relativizeUrls

tableOfContents :: Pandoc -> String
tableOfContents document = case query heading (walk clearNote document) of
    [] -> ""
    headings -> "<ul>" ++ concatMap renderHeading headings ++ "</ul>"
  where
    -- Headings inside footnotes belong to the note, not the article outline.
    clearNote :: Inline -> Inline
    clearNote (Note _) = Note []
    clearNote inline = inline

    heading :: Block -> [(Int, T.Text, T.Text)]
    heading (Header level (identifier, _, _) title)
        | level == 2 || level == 3 = [(level, identifier, stringify title)]
    heading _ = []

    renderHeading (level, identifier, title) =
        "<li class=\"toc-level-" ++ show level ++ "\"><a href=\"#" ++
        escapeHtml (T.unpack identifier) ++ "\">" ++
        escapeHtml (T.unpack title) ++ "</a></li>"

hasFootnotes :: Pandoc -> Bool
hasFootnotes = not . null . query note
  where
    note :: Inline -> [()]
    note (Note _) = [()]
    note _ = []
