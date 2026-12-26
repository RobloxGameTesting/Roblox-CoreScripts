local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local result = require(InlineRichText.Logger):new(script.Name)

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Types = require(InlineRichText.Types)

local InlineLayout = require(parent.InlineLayout)
local inlineLayout = InlineLayout.Components.InlineLayout

local NodeType = require(InlineRichText.Enums.NodeType)
local parseXml = require(InlineRichText.Parser.parseXml)
local processChildren = require(InlineRichText.Renderer.processChildren)
local TextSpanRenderer = require(InlineRichText.Renderer.NodeRenderers.TextSpanRenderer)
local LinkRenderer = require(InlineRichText.Renderer.NodeRenderers.LinkRenderer)
local IconRenderer = require(InlineRichText.Renderer.NodeRenderers.IconRenderer)
local HardbreakRenderer = require(InlineRichText.Renderer.NodeRenderers.HardbreakRenderer)
local useLinkerOnActivated = require(InlineRichText.Linker.useLinkerOnActivated)
local LinkType = require(InlineRichText.Enums.LinkType)
local LinkBehavior = require(InlineRichText.Enums.LinkBehavior)
local getLinkType = require(InlineRichText.Linker.getLinkType)

local function createDefaultRootNode(text: string)
	return {
		name = "ROOT",
		text = "",
		type = NodeType.Root,
		children = {
			{
				name = "TEXT",
				text = "",
				type = NodeType.InlineCustom,
				children = {
					{
						name = "PLAINTEXT",
						text = text,
						type = NodeType.Plaintext,
						children = {},
						attributes = {},
						index = 2,
					},
				},
				attributes = {},
				index = 1,
			},
		},
		attributes = {},
		index = 0,
	}
end

local v = {}
v.TEXT_SPAN = TextSpanRenderer
v.LINK = LinkRenderer
v.ICON = IconRenderer
v.BREAK = HardbreakRenderer

local byLinkType = {
	[LinkType.Http] = LinkBehavior.Webview,
	[LinkType.LinkingProtocolRegistered] = LinkBehavior.LinkingProtocol,
	[LinkType.Default] = LinkBehavior.ErrorToast,
}
local v2 = {
	evaluateLinkBehavior = function(_: string, linkType)
		return byLinkType[linkType] or LinkBehavior.ErrorToast
	end,
	errorToastText = nil,
	onActivatedSubscriber = nil,
}

local function InlineRichTextRenderer(props)
	local ast = props.ast
	local text = props.text
	local result2 = React.useMemo(function()
		if ast then
			return ast
		end
		local xml, v = parseXml(text, props.parserOptions)
		if not xml then
			result:warning(`Error parsing XML input into AST: {v}`)
			return createDefaultRootNode(text)
		end
		return v
	end, { text, ast })

	local tokens = Foundation.Hooks.useTokens()
	local default = tokens.Color.Content.Default
	local v3 = {
		Font = Enum.Font.BuilderSans,
		FontSize = tokens.FontSize.FontSize_400,
		LineHeight = tokens.LineHeight.LineHeight_140,
	}

	local union = Cryo.Dictionary.union(v2, props.linkerOptions or {})
	local linkerOnActivated = useLinkerOnActivated({ errorToastTextOverride = union.errorToastText })
	local onActivated = React.useCallback(function(p)
		linkerOnActivated(p)
		if union.onActivatedSubscriber then
			local success, result3 = pcall(function(): boolean
				union.onActivatedSubscriber(p)
				return true
			end)
			if not success then
				result:warning(`Error notifying link activation subscriber: {tostring(result3)}`)
			end
		end
	end, { union.onActivatedSubscriber, linkerOnActivated })
	local evaluateLinkBehavior = React.useCallback(function(p: string)
		return union.evaluateLinkBehavior(p, getLinkType(p))
	end, { union.evaluateLinkBehavior })

	local result3 = React.useMemo(
		function()
			return {
				inlineCustomRenderers = Cryo.Dictionary.join(v, props.renderers or {}),
				processChildren = processChildren,
				nodeProps = props.nodeProps or {},
				styles = {
					textStyle = Cryo.Dictionary.union(default, props.textStyle or {}),
					fontStyle = Cryo.Dictionary.union(v3, props.fontStyle or {}),
				},
				tokens = tokens,
				linker = {
					onActivated = onActivated,
					evaluateLinkBehavior = evaluateLinkBehavior,
				},
			}
		end,
		{
			props.renderers,
			props.nodeProps,
			props.textStyle,
			props.fontStyle,
			onActivated,
			evaluateLinkBehavior,
		}
	)
	local elements = React.useMemo(function()
		return processChildren(result2, result3)
	end, { result2 and result2.children, result3 })

	return React.createElement(Foundation.View, props.wrapperProps, {
		RichTextRoot = React.createElement(inlineLayout, {
			Elements = elements,
			HorizontalAlignment = props.HorizontalAlignment,
			VerticalPadding = UDim.new(
				0,
				result3.styles.fontStyle.FontSize * (result3.styles.fontStyle.LineHeight - 1) / 2
			),
		}),
	})
end

return InlineRichTextRenderer