local CommonMark = script:FindFirstAncestor("CommonMark")
local AttributeProvider = require(CommonMark.renderer.html.AttributeProvider)
local AttributeProviderContext = require(CommonMark.renderer.html.AttributeProviderContext)
local AttributeProviderFactory = require(CommonMark.renderer.html.AttributeProviderFactory)
local DefaultUrlSanitizer = require(CommonMark.renderer.html.DefaultUrlSanitizer)
local HtmlNodeRendererContext = require(CommonMark.renderer.html.HtmlNodeRendererContext)
local HtmlNodeRendererFactory = require(CommonMark.renderer.html.HtmlNodeRendererFactory)
local HtmlWriter = require(CommonMark.renderer.html.HtmlWriter)
local NodeRenderer = require(CommonMark.renderer.NodeRenderer)
local UrlSanitizer = require(CommonMark.renderer.html.UrlSanitizer)

return {
	AttributeProvider = nil,
	AttributeProviderContext = nil,
	AttributeProviderFactory = nil,
	DefaultUrlSanitizer = nil,
	HtmlNodeRendererContext = nil,
	HtmlNodeRendererFactory = nil,
	HtmlWriter = nil,
	NodeRenderer = nil,
	UrlSanitizer = nil,
}