local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local FFlagEnableOpenGameItemDetailsAction = require(parent.SharedFlags).FFlagEnableOpenGameItemDetailsAction
local FFlagSduiRemoveGamePassFromInventory = require(parent.SharedFlags).FFlagSduiRemoveGamePassFromInventory
local FFlagSduiToggleGamePassVote = require(parent.SharedFlags).FFlagSduiToggleGamePassVote

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local function registerExperienceStoreActions()
	local v = {
		[SduiActionType.RefreshDeveloperProducts] = {
			lazyHandler = function()
				return require(ExperienceStoreServerDrivenUi.Actions.SduiRefreshDeveloperProductsAction)
			end,
		},
		[SduiActionType.OpenGameItemDetails] = if FFlagEnableOpenGameItemDetailsAction
			then {
				lazyHandler = function()
					return require(ExperienceStoreServerDrivenUi.Actions.SduiOpenGameItemDetailsAction)
				end,
			}
			else nil,

		[SduiActionType.RemoveGamePassFromInventory] = if FFlagSduiRemoveGamePassFromInventory
			then {
				lazyHandler = function()
					return require(ExperienceStoreServerDrivenUi.Actions.SduiRemoveGamePassFromInventoryAction)
				end,
			}
			else nil,

		[SduiActionType.ToggleGamePassVote] = if FFlagSduiToggleGamePassVote
			then {
				lazyHandler = function()
					return require(ExperienceStoreServerDrivenUi.Actions.SduiToggleGamePassVoteAction)
				end,
			}
			else nil,
	}

	getSduiActionHandlerRegistry().registerActionHandlerConfigs(v)
end

return registerExperienceStoreActions