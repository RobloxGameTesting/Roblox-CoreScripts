local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local FFlagLuaAppSduiVerificationUpsellActions = require(parent.SharedFlags).FFlagLuaAppSduiVerificationUpsellActions
local FFlagEditProfileFramesEnabled = require(parent.SharedFlags).FFlagEditProfileFramesEnabled
local FFlagAddSDUIEditProfileFramesAction = require(parent.SharedFlags).FFlagAddSDUIEditProfileFramesAction

local FFlagLuaAppExperienceLeaderboardSeeAllEnabled = require(parent.SharedFlags).FFlagLuaAppExperienceLeaderboardSeeAllEnabled

local function registerSocialActions()
	local v = {
		[SduiActionType.OpenFacialAgeEstimation] = if not FFlagLuaAppSduiVerificationUpsellActions
			then {
				lazyHandler = function()
					return require(SocialServerDrivenUi.Actions.SduiOpenFacialAgeEstimationAction)
				end,
			}
			else nil,

		[SduiActionType.OpenAddConnectionsPage] = {
			lazyHandler = function()
				return require(SocialServerDrivenUi.Actions.SduiOpenAddConnectionsPageAction)
			end,
		},
		[SduiActionType.OpenMarketplace] = {
			lazyHandler = function()
				return require(SocialServerDrivenUi.Actions.SduiOpenMarketplaceAction)
			end,
		},
		[SduiActionType.HideProfileCompletion] = {
			lazyHandler = function()
				return require(SocialServerDrivenUi.Actions.SduiHideProfileCompletionAction)
			end,
		},
		[SduiActionType.RequestFriendship] = {
			lazyHandler = function()
				return require(SocialServerDrivenUi.Actions.SduiRequestFriendshipAction)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.OpenProfileFramesEditor] = if FFlagEditProfileFramesEnabled and FFlagAddSDUIEditProfileFramesAction
			then {
				lazyHandler = function()
					return require(SocialServerDrivenUi.Actions.SduiOpenProfileFramesEditorAction)
				end,
			}
			else nil,

		[SduiActionType.OpenTrustedFriendsUpsellModal] = {
			lazyHandler = function()
				return require(SocialServerDrivenUi.Actions.SduiOpenTrustedFriendsUpsellModalAction)
			end,
		},
		[SduiActionType.RecordPartyChatConversationUpsellAcknowledgement] = {
			lazyHandler = function()
				return require(SocialServerDrivenUi.Actions.SduiRecordPartyChatConversationUpsellAcknowledgementAction)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.OpenExperienceLeaderboardSeeAll] = if FFlagLuaAppExperienceLeaderboardSeeAllEnabled
			then {
				lazyHandler = function()
					return require(SocialServerDrivenUi.Actions.SduiOpenExperienceLeaderboardSeeAllAction)
				end,
			}
			else nil,
	}

	getSduiActionHandlerRegistry().registerActionHandlerConfigs(v)
end

return registerSocialActions