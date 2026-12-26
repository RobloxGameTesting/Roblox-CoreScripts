local GuiService = game:GetService("GuiService")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local wasLastInputGamepad = require(parent.RoactUtils).wasLastInputGamepad
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens

local InventoryRecentSearchTermsAppStorage = require(AvatarExperienceSearch.Utils.InventoryRecentSearchTermsAppStorage)
local SuggestedItemList = require(AvatarExperienceSearch.Components.SuggestedItemList)
local SuggestedItemTypeEnum = require(AvatarExperienceSearch.Enums.SuggestedItemTypeEnum)
local InventorySearchEntryPointEnum = require(AvatarExperienceSearch.Enums.InventorySearchEntryPointEnum)
local InventorySearchLandingPageView = require(script.Parent.InventorySearchLandingPageView)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendPassthroughUnifiedEventLog = AvatarExperienceAnalytics.sendPassthroughUnifiedEventLog
local MarketplaceUnifiedAction = AvatarExperienceAnalytics.UnifiedEventLogEnums.MarketplaceUnifiedAction
local INVENTORY_SEARCH_LANDING = AvatarExperienceAnalytics.Enums.UnifiedLoggingElementNameEnums.INVENTORY_SEARCH_LANDING
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXInventorySearchUnifiedLogging = AvatarExperienceFlags.FFlagAXInventorySearchUnifiedLogging

local _ = {
	SUBMIT = "SUBMIT",
	RECENT_TERM = "RECENT_TERM",
	CANCEL_BUTTON = "CANCEL_BUTTON",
	OTHER = "OTHER",
}

local function sendLandingPageEvent(action, elementMetadata: string?) -- 2 equivalent calls inferred from this helper
	sendPassthroughUnifiedEventLog({
		action = action,
		elementName = INVENTORY_SEARCH_LANDING.PAGE,
		surface = unifiedLoggingSurface.INVENTORY_SEARCH_LANDING_PAGE,
		elementMetadata = elementMetadata,
	})
end

local function sendLandingClick(elementName: string, keyword: string?, itemPosition: number?) -- 4 equivalent calls inferred from this helper
	sendPassthroughUnifiedEventLog({
		action = MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		elementName = elementName,
		surface = unifiedLoggingSurface.INVENTORY_SEARCH_LANDING_PAGE,
		keyword = keyword,
		itemPosition = itemPosition,
	})
end

local options = {
	placeholder = "Feature.Avatar.Placeholder.SearchInventory",
	recentSearchesTitle = "Feature.Avatar.Label.SearchLandingPage.Title.RecentSearches",
}

local function mapTokens(p)
	return { horizontalPadding = p.Size.Size_300 }
end

local function useInventorySearchLandingPageViewModel(data)
	local localization = useLocalization(options)
	local designTokens = useDesignTokens(mapTokens)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local initialQuery = data.initialQuery or ""
	local state, onChangeQuery = React.useState(initialQuery)
	local state2, setState = React.useState(InventoryRecentSearchTermsAppStorage.getTerms)

	local callback = React.useCallback(function(value: string)
		local trimmed = Dash.trim(value)
		if trimmed == "" then
			return
		end
		setState(InventoryRecentSearchTermsAppStorage.addTerm(trimmed))
		data.onSubmitQuery(trimmed)
	end, { data.onSubmitQuery })

	local ref3 = if FFlagAXInventorySearchUnifiedLogging then React.useRef(nil) else nil

	local onSubmitQuery = if FFlagAXInventorySearchUnifiedLogging
		then React.useCallback(function(value: string)
			local trimmed = Dash.trim(value)
			if trimmed ~= "" then
				if ref3 then
					ref3.current = "SUBMIT"
				end
				sendLandingClick(INVENTORY_SEARCH_LANDING.SUBMIT, trimmed) -- inferred equivalent call
			end
			callback(value)
		end, { callback })
		else callback

	local onCancel = if FFlagAXInventorySearchUnifiedLogging
		then React.useCallback(function()
			if ref3 then
				ref3.current = "CANCEL_BUTTON"
			end
			sendLandingClick(INVENTORY_SEARCH_LANDING.CANCEL_BUTTON) -- inferred equivalent call
			data.onCancel()
		end, { data.onCancel })
		else data.onCancel

	if FFlagAXInventorySearchUnifiedLogging then
		React.useEffect(function()
			local HttpService = game:GetService("HttpService")

			sendLandingPageEvent(MarketplaceUnifiedAction.PAGE_VIEW, if data.entryPoint then HttpService:JSONEncode({ -- inferred equivalent call
				entryPoint = data.entryPoint,
			}) else nil)

			return function()
				local current = if ref3 then ref3.current else nil

				sendLandingPageEvent(MarketplaceUnifiedAction.PAGE_EXIT, HttpService:JSONEncode({ -- inferred equivalent call
					exitReason = current or "OTHER",
				}))
			end
		end, { data.entryPoint })
	end

	local onClearQuery = React.useCallback(function()
		if FFlagAXInventorySearchUnifiedLogging then
			sendLandingClick(INVENTORY_SEARCH_LANDING.CLEAR_BUTTON) -- inferred equivalent call
		end
		onChangeQuery("")
	end, {})

	local recentTerms = React.useMemo(function()
		local result = {}
		for k, text in InventoryRecentSearchTermsAppStorage.findTermsForQuery(state) do
			local v = {
				text = text,
				type = SuggestedItemTypeEnum.Recent,
				onActivate = function()
					if FFlagAXInventorySearchUnifiedLogging then
						if ref3 then
							ref3.current = "RECENT_TERM"
						end
						sendLandingClick(INVENTORY_SEARCH_LANDING.RECENT_TERM, text, k) -- inferred equivalent call
					end
					callback(text)
				end,
				onRemove = function()
					setState(InventoryRecentSearchTermsAppStorage.removeTerm(text))

					if wasLastInputGamepad() and ref.current then
						GuiService.SelectedCoreObject = ref.current
					end
				end,
			}
			table.insert(result, v)
		end
		return result
	end, { state, state2, callback })

	return {
		initialQuery = initialQuery,
		placeholder = localization.placeholder,
		recentSearchesTitle = localization.recentSearchesTitle,
		hasQuery = state ~= "",
		recentTerms = recentTerms,
		shouldShowEmptyState = #recentTerms == 0 and state == "",
		padding = {
			top = data.statusBarHeight or 0,
			left = designTokens.horizontalPadding,
			right = designTokens.horizontalPadding,
		},
		searchBarRef = ref,
		firstRecentTermRef = ref2,
		onChangeQuery = onChangeQuery,
		onSubmitQuery = onSubmitQuery,
		onClearQuery = onClearQuery,
		onCancel = onCancel,
	}
end

return useInventorySearchLandingPageViewModel