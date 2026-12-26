local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local FFlagSduiDismissPromptAction = require(parent.SharedFlags).FFlagSduiDismissPromptAction
local FFlagLuaAppSduiMovePromptsActions = require(parent.SharedFlags).FFlagLuaAppSduiMovePromptsActions
local FFlagSduiActionSequence = require(parent.SharedFlags).FFlagSduiActionSequence
local FFlagSduiNavigate = require(parent.SharedFlags).FFlagSduiNavigate
local FFlagSduiSetPageScopeFieldAction = require(SduiSharedContent.Flags.FFlagSduiSetPageScopeFieldAction)
local FFlagSduiReactionsComponent = require(parent.SharedFlags).FFlagSduiReactionsComponent

local function registerSharedActions()
	local v = {
		[SduiActionType.CustomAnalyticsEvent] = {
			lazyHandler = function()
				return require(SduiSharedContent.Actions.SduiAnalyticsEventAction)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.LoadMoreFromApi] = {
			lazyHandler = function()
				return require(SduiSharedContent.Actions.SduiLoadMoreFromApi)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.RefreshFromApi] = {
			lazyHandler = function()
				return require(SduiSharedContent.Actions.SduiRefreshFromApi)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.Share] = {
			lazyHandler = function()
				return require(SduiSharedContent.Actions.SduiShareAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenSocialProofUserListSheet] = {
			lazyHandler = function()
				return require(SduiSharedContent.Actions.SduiOpenSocialProofUserListSheetAction)
			end,
			skipUnifiedLogging = true,
		},

		[SduiActionType.DismissPrompt] = if FFlagSduiDismissPromptAction and not FFlagLuaAppSduiMovePromptsActions
			then {
				lazyHandler = function()
					return require(SduiSharedContent.Actions.SduiDismissPromptAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.ShowToast] = {
			lazyHandler = function()
				return require(SduiSharedContent.Actions.SduiShowToastAction)
			end,
			skipUnifiedLogging = false,
		},

		[SduiActionType.ActionSequence] = if FFlagSduiActionSequence
			then {
				lazyHandler = function()
					return require(SduiSharedContent.Actions.SduiActionSequenceAction)
				end,
				skipUnifiedLogging = true,
			}
			else nil,

		[SduiActionType.Navigate] = if FFlagSduiNavigate
			then {
				lazyHandler = function()
					return require(SduiSharedContent.Actions.SduiNavigateAction)
				end,
			}
			else nil,

		[SduiActionType.SetPageScopeField] = if FFlagSduiSetPageScopeFieldAction
			then {
				lazyHandler = function()
					return require(SduiSharedContent.Actions.SduiSetPageScopeFieldAction)
				end,
			}
			else nil,

		[SduiActionType.ToggleContentReaction] = if FFlagSduiReactionsComponent
			then {
				lazyHandler = function()
					return require(SduiSharedContent.Actions.SduiToggleContentReactionAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,
	}

	getSduiActionHandlerRegistry().registerActionHandlerConfigs(v)
end

return registerSharedActions