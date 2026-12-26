local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local React = require(parent.React)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local Types = require(InlineRichText.Types)

local FFlagInlineRichTextUseWebViewService = require(parent.SharedFlags).FFlagInlineRichTextUseWebViewService
local openWebView = require(InlineRichText.Utils.openWebView)

local function useNavigateToWebview(_: nil)
	if FFlagInlineRichTextUseWebViewService then
		return React.useCallback(function(p: string)
			openWebView(p)
		end, {})
	end
	local dispatch = useDispatch()
	return React.useCallback(function(detail: string)
		local v = {
			name = AppPage.GenericWebPage,
			detail = detail,
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch })
end

return useNavigateToWebview