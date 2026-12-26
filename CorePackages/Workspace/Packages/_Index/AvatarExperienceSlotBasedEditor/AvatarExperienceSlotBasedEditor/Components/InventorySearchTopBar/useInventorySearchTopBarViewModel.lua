local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local React = require(parent.React)

local useNavigation = require(parent.Navigation).useNavigation
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen
local useAvatarEditorStores = require(AvatarExperienceSlotBasedEditor.Context.useAvatarEditorStores)

local inventorySearchEntryPointEnum = require(parent.AvatarExperienceSearch).Enums.InventorySearchEntryPointEnum
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendUnifiedEventLog = AvatarExperienceAnalytics.sendUnifiedEventLog
local MarketplaceUnifiedAction = AvatarExperienceAnalytics.UnifiedEventLogEnums.MarketplaceUnifiedAction
local INVENTORY_SEARCH_TOP_BAR = AvatarExperienceAnalytics.Enums.UnifiedLoggingElementNameEnums.INVENTORY_SEARCH_TOP_BAR
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface

local FFlagAXInventorySearchUnifiedLogging = require(parent.AvatarExperienceFlags).FFlagAXInventorySearchUnifiedLogging

local useInventorySearchQuery = require(AvatarExperienceSlotBasedEditor.Hooks.useInventorySearchQuery)

local InventorySearchTopBarView = require(script.Parent.InventorySearchTopBarView)

local function useInventorySearchTopBarViewModel()
	local inventorySearchStore = useAvatarEditorStores().inventorySearchStore
	local query = useInventorySearchQuery()
	local navigation = useNavigation()
	local ref = React.useRef(nil)

	local onFocus = React.useCallback(function(textBox)
		textBox:ReleaseFocus()

		if inventorySearchStore and inventorySearchStore.getQuery(false) ~= "" then
			navigation.navigate(
				avatarScreen.InventorySearchLanding,
				if FFlagAXInventorySearchUnifiedLogging then { entryPoint = inventorySearchEntryPointEnum.SearchBar } else nil
			)
		end
	end, { inventorySearchStore, navigation })

	local onClear = React.useCallback(function()
		if inventorySearchStore then
			inventorySearchStore.clearQuery()
		end
		navigation.navigate(
			avatarScreen.InventorySearchLanding,
			if FFlagAXInventorySearchUnifiedLogging then { entryPoint = inventorySearchEntryPointEnum.ClearButton } else nil
		)
	end, { inventorySearchStore, navigation })

	local onCancel = React.useCallback(function()
		if inventorySearchStore then
			inventorySearchStore.clearQuery()
		end
		if FFlagAXInventorySearchUnifiedLogging then
			sendUnifiedEventLog({
				action = MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
				elementName = INVENTORY_SEARCH_TOP_BAR.CANCEL_BUTTON,
				surface = unifiedLoggingSurface.CUSTOMIZE,
			})
		end
	end, { inventorySearchStore })

	return {
		query = query,
		searchBarRef = ref,
		onFocus = onFocus,
		onClear = onClear,
		onCancel = onCancel,
	}
end

return useInventorySearchTopBarViewModel