local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local translate = require(script.Parent.translate)

local FFlagAbuseReportTranslateColorWrapper = require(GenericAbuseReporting.Flags.FFlagAbuseReportTranslateColorWrapper)

local useTokens = Foundation.Hooks.useTokens

local translateIntoString = translate.translateIntoString
local translateIntoRichTextString = translate.translateIntoRichTextString

local context = React.createContext(nil)

local function ArTranslationProvider(props)
	local tokens = if FFlagAbuseReportTranslateColorWrapper then useTokens() else nil

	local text = if FFlagAbuseReportTranslateColorWrapper then `#{tokens.Color.Content.Link.Color3:ToHex()}` else nil

	local value = React.useMemo(function()
		local function translateIntoString2(p)
			return translateIntoString(props.translations, p)
		end

		local function translateIntoRichTextString2(p, flag: boolean?)
			return translateIntoRichTextString(props.translations, p, text, flag)
		end

		return {
			translateIntoString = translateIntoString2,
			translateIntoRichTextString = translateIntoRichTextString2,
		}
	end, { props.translations, text })

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function useArTranslation()
	local context2 = React.useContext(context)

	if not context2 then
		error(
			"Invalid use of `useArTranslation` hook. Ensure your component has an ancestor wrapped in `ArTranslationProvider`"
		)
	end

	return context2
end

return {
	ArTranslationContext = context,
	ArTranslationProvider = ArTranslationProvider,
	useArTranslation = useArTranslation,
}