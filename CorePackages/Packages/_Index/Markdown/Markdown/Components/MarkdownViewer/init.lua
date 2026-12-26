local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Dash = require(parent2.Dash)
local Foundation = require(parent2.Foundation)
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local MarkdownCore = require(parent2.MarkdownCore)

local CommonMarkComplianceParser = require(parent.Parsers.CommonMarkComplianceParser)
local Flags = require(parent.Flags)
local Types = require(parent.Types)
local MarkdownRenderer = require(script.MarkdownRenderer)
local loadRecycledInlineLayout = require(parent.Utils.loadRecycledInlineLayout)
local shouldUseRecycledInlineLayout = require(parent.Utils.shouldUseRecycledInlineLayout)
local flags = MarkdownCore.Flags

local function profileParser(parserProfile: string?) -- 1 equivalent call inferred from this helper
	if parserProfile == "RobloxMarkdown" then
		return require(parent.Parsers.RobloxMarkdown.RendererParser)
	elseif parserProfile == "CommonMark" then
		return require(parent.Parsers.CommonMark.RendererParser)
	end
	return nil
end

local done = false

local function warnAboutCustomRenderers() -- 1 equivalent call inferred from this helper
	if done then
		return
	end
	done = true
	warn(
		"MarkdownViewer: custom Renderers or AdditionalFeatureRenderers keep this viewer on the old InlineLayout. Return RecycledInlineLayout Elements (context.recycledInlineLayout) from inline renderers and set ForceRecycledInlineLayout = true to migrate, or false to stay on the old InlineLayout without this warning."
	)
end

local function MarkdownViewer(props)
	local tokens = useTokens()

	local success, result = shouldUseRecycledInlineLayout(props, Flags)
	if result then
		warnAboutCustomRenderers() -- inferred equivalent call
	end
	local recycledInlineLayout = if success then loadRecycledInlineLayout() else nil

	if not flags.FFlagMarkdownAssistantParity and not props.Markdown and not props.Ast then
		warn("MarkdownViewer requires either a Markdown string or an Ast in props")
		return nil
	end

	local userRenderers = React.useMemo(
		function()
			return Dash.join(
				MarkdownRenderer.defaultRenderers,
				props.Renderers or {},
				props.AdditionalFeatureRenderers or {}
			)
		end,
		if flags.FFlagMarkdownAssistantParity then { props.Renderers, props.AdditionalFeatureRenderers } else { props.Renderers }
	)

	local v = if (flags.FFlagMarkdownTables or flags.FFlagMarkdownTagFallbacks) and props.IsStreaming
		then { isStreaming = true }
		else nil

	local v2
	if flags.FFlagMarkdownTables or flags.FFlagMarkdownTagFallbacks then
		v2 = { props.Markdown, props.Ast, props.IsStreaming, props.ParserProfile }
	else
		v2 = { props.Markdown, props.Ast, props.ParserProfile }
	end

	local v3, v4 = React.useMemo(function()
		if props.Ast then
			return true, props.Ast
		end
		if props.Markdown then
			local fFlagMarkdownDefaultRobloxProfile = Flags.FFlagMarkdownDefaultRobloxProfile
			local v3
			if Flags.FFlagMarkdownUseRobloxProfileParser or fFlagMarkdownDefaultRobloxProfile then
				v3 = profileParser(props.ParserProfile or fFlagMarkdownDefaultRobloxProfile and "RobloxMarkdown" or nil) -- inferred equivalent call
			end

			local safeParse, v4

			if v3 ~= nil then
				safeParse, v4 = v3.safeParse(props.Markdown, v)
			else
				safeParse, v4 = CommonMarkComplianceParser.safeParse(props.Markdown, v)
			end
			if not safeParse then
				if props.OnError then
					props.OnError(v4)
				else
					warn("MarkdownViewer: Error parsing markdown.", v4)
				end
			end
			return safeParse, v4
		end
		return true, nil
	end, v2)

	local children = React.useMemo(
		function()
			if not v3 then
				return nil
			end
			return MarkdownRenderer.render(v4, {
				userRenderers = userRenderers,
				linkCallback = props.LinkCallback,
				markdownRendererProps = props.MarkdownRendererProps,
				colorScheme = props.ColorScheme,
				tokens = tokens,
				recycledInlineLayout = recycledInlineLayout,
			})
		end,
		if flags.FFlagMarkdownAssistantParity then {
			v3,
			v4,
			props.LinkCallback,
			props.MarkdownRendererProps,
			props.ColorScheme,
			userRenderers,
			tokens,
			recycledInlineLayout,
		} else {
			v3,
			v4,
			props.LinkCallback,
			props.MarkdownRendererProps,
			props.ColorScheme,
			userRenderers,
			recycledInlineLayout,
		}
	)

	if flags.FFlagMarkdownAssistantParity and not props.Markdown and not props.Ast then
		warn("MarkdownViewer requires either a Markdown string or an Ast in props")
		return nil
	end

	if not v3 then
		return props.Fallback or React.createElement(
			View,
			Dash.join(
				{ tag = "size-full-0 auto-y", backgroundStyle = { Transparency = 1 } },
				props.WrapperProps or {}
			),
			React.createElement(Text, { Text = "Failed to parse the provided markdown" })
		)
	end

	return React.createElement(
		View,
		Dash.join(
			{
				tag = "col size-full-0 auto-y",
				backgroundStyle = { Transparency = 1 },
				BorderSizePixel = 0,
			},
			props.WrapperProps or {}
		),
		if recycledInlineLayout then React.createElement(recycledInlineLayout.RecyclingScope, nil, children) else children
	)
end

return MarkdownViewer