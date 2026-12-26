local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiComponentRegistry = SduiCoreSystem.getSduiComponentRegistry
local SduiComponentType = SduiCoreSystem.SduiComponentType

local FFlagSduiGameItemsComponent = require(parent.SharedFlags).FFlagSduiGameItemsComponent
local FFlagSduiLocalFeedFilter = require(parent.SharedFlags).FFlagSduiLocalFeedFilter

local function registerExperienceStoreComponents()
	local v = {
		[SduiComponentType.PillTabsCarousel] = if FFlagSduiLocalFeedFilter
			then {
				getLazyComponent = function()
					return require(ExperienceStoreServerDrivenUi.Components.SduiPillTabsCarousel)
				end,
			}
			else nil,

		[SduiComponentType.VirtualGameItemText] = if FFlagSduiGameItemsComponent
			then {
				getLazyComponent = function()
					return require(ExperienceStoreServerDrivenUi.Components.SduiVirtualGameItemText)
				end,
			}
			else nil,
	}

	getSduiComponentRegistry().registerComponentDefinitions(v)
end

return registerExperienceStoreComponents