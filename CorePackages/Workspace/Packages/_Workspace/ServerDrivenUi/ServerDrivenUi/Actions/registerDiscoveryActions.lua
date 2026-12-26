local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local FFlagSduiOpenSearchResultsTabAction = require(parent.SharedFlags).FFlagSduiOpenSearchResultsTabAction
local FFlagLuaAppSduiOpenExternalLinkAction = require(parent.SharedFlags).FFlagLuaAppSduiOpenExternalLinkAction

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local FFlagSduiActionsUpdateFiresOwnTelemetry = require(parent.SharedFlags).FFlagSduiActionsUpdateFiresOwnTelemetry
local FFlagSduiChartsSortDetailGenreFilter = require(parent.SharedFlags).FFlagSduiChartsSortDetailGenreFilter
local FFlagSduiSearchGuidedPills = require(parent.SharedFlags).FFlagSduiSearchGuidedPills
local FFlagSduiAiOverviewEnabled = require(parent.SharedFlags).FFlagSduiAiOverviewEnabled
local FFlagSduiPinShortcutAction = require(parent.SharedFlags).FFlagSduiPinShortcutAction
local FFlagLuaAppSduiHomePageSupport = require(parent.SharedFlags).FFlagLuaAppSduiHomePageSupport
local FFlagLuaAppSduiGameTileFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFeedback
local FFlagLuaAppSupportInterestTagCatcher = require(parent.SharedFlags).FFlagLuaAppSupportInterestTagCatcher

local FFlagLuaAppNotInterestedTileFeedbackButton = require(parent.SharedFlags).FFlagLuaAppNotInterestedTileFeedbackButton
local FFlagAXOwnMarketplaceTryOnAction = require(parent.SharedFlags).FFlagAXOwnMarketplaceTryOnAction

local function registerDiscoveryActions()
	local v = {
		[SduiActionType.DismissDialog] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiDismissDialogAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.Link] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiLinkAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenFaeTrialUpsell] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenFaeTrialUpsellAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenAbuseReport] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenAbuseReportAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenGameDetails] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenGameDetailsAction)
			end,
			skipUnifiedLogging = if FFlagSduiActionsUpdateFiresOwnTelemetry then true else false,
		},
		[SduiActionType.OpenBadgeDetails] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenBadgeDetailsAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenBadgesSeeAll] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenBadgesSeeAllAction)
			end,
			lazyTelemetryHandler = function()
				return require(ServerDrivenUi.Actions.TelemetryHandlers.SduiGameDetailsSubpageTelemetryHandler)
			end,
		},
		[SduiActionType.OpenExperienceStoreSeeAll] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenExperienceStoreSeeAllAction)
			end,
			lazyTelemetryHandler = function()
				return require(ServerDrivenUi.Actions.TelemetryHandlers.SduiGameDetailsSubpageTelemetryHandler)
			end,
		},
		[SduiActionType.OpenProfile] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenProfileAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenJoinFriends] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenJoinFriendsAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenSeeAll] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenSeeAllAction)
			end,
			skipUnifiedLogging = if FFlagSduiActionsUpdateFiresOwnTelemetry then true else false,
		},
		[SduiActionType.OpenSearchResultsTab] = if FFlagSduiOpenSearchResultsTabAction
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiOpenSearchResultsTabAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.OpenSearchResultsWithQuery] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenSearchResultsWithQueryAction)
			end,
			lazyTelemetryHandler = function()
				return require(ServerDrivenUi.Actions.TelemetryHandlers.SduiOpenSearchResultsWithQueryTelemetryHandler)
			end,
			skipUnifiedLogging = true,
		},

		[SduiActionType.OpenExternalLink] = if FFlagLuaAppSduiOpenExternalLinkAction
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiOpenExternalLinkAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.OpenSocialLink] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenSocialLinkAction)
			end,
			lazyTelemetryHandler = function()
				return require(ServerDrivenUi.Actions.TelemetryHandlers.SduiLeavingRobloxTelemetryHandler)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.OpenSongDetail] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenSongDetailAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenAmpWizard] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenAmpWizardAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.ToggleExperienceFavorite] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiToggleExperienceFavoriteAction)
			end,
		},
		[SduiActionType.ToggleExperienceFollow] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiToggleExperienceFollowAction)
			end,
		},
		[SduiActionType.ToggleExperienceVote] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiToggleExperienceVoteAction)
			end,
		},
		[SduiActionType.DismissGameFeedback] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiDismissGameFeedbackAction)
			end,
		},
		[SduiActionType.OpenGameFeedbackForm] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenGameFeedbackFormAction)
			end,
		},
		[SduiActionType.AiOverviewFeedback] = if FFlagSduiAiOverviewEnabled
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiAiOverviewFeedbackAction)
				end,
				skipUnifiedLogging = true,
			}
			else nil,

		[SduiActionType.OpenSponsoredTooltip] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenSponsoredTooltipAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.SetGameTileNotInterested] = if FFlagLuaAppSduiGameTileFeedback
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiSetGameTileNotInterestedAction)
				end,
				skipUnifiedLogging = true,
			}
			else nil,

		[SduiActionType.UndoGameTileNotInterested] = if FFlagLuaAppSduiGameTileFeedback
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiUndoGameTileNotInterestedAction)
				end,
				skipUnifiedLogging = true,
			}
			else nil,

		[SduiActionType.SubmitInterestTags] = if FFlagLuaAppSupportInterestTagCatcher
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiSubmitInterestTagsAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.OpenGameNotInterestedFeedback] = if FFlagLuaAppSduiGameTileFeedback and FFlagLuaAppNotInterestedTileFeedbackButton
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiOpenGameNotInterestedFeedbackAction)
				end,
				skipUnifiedLogging = true,
			}
			else nil,

		[SduiActionType.OpenMarketplaceTryOn] = if FFlagAXOwnMarketplaceTryOnAction
			then nil
			else {
				lazyHandler = function()
					return require(parent.AvatarExperienceAnalytics).getSduiOpenMarketplaceTryOnAction()
				end,
				skipUnifiedLogging = false,
			},
		[SduiActionType.PlayButtonClick] = {
			lazyHandler = function()
				return nil
			end,
			skipUnifiedLogging = if FFlagSduiActionsUpdateFiresOwnTelemetry then true else false,
		},
		[SduiActionType.OpenTooltip] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenTooltipAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.RemoveBadgeFromInventory] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiRemoveBadgeFromInventoryAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.RsvpToEvent] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiRsvpToEventAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenEventDetails] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenEventDetailsAction)
			end,
			firesOwnTelemetry = false,
		},
		[SduiActionType.OpenGameInvite] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenGameInviteAction)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.LaunchExperience] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiLaunchExperienceAction)
			end,
			firesOwnTelemetry = false,
		},
		[SduiActionType.OpenChartsSortDetail] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenChartsSortDetailAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.OpenPurchasePrompt] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.OpenPurchasePrompt.SduiOpenPurchasePromptAction)
			end,
		},
		[SduiActionType.OpenSubscriptionPurchasePage] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenSubscriptionPurchasePageAction)
			end,
		},
		[SduiActionType.OpenSduiOverlay] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiOpenSduiOverlayAction)
			end,
			firesOwnTelemetry = false,
		},
		[SduiActionType.ApplyChartsFilter] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiApplyChartsFilterAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.RefreshGamePasses] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiRefreshGamePassesAction)
			end,
		},
		[SduiActionType.RefreshPlayability] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiRefreshPlayabilityAction)
			end,
		},
		[SduiActionType.EnableEventNotifications] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiEnableEventNotificationsAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.DismissEventNotificationsModal] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiDismissEventNotificationsModalAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.ReportSurfaceLoadTimeMilestone] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiReportSurfaceLoadTimeMilestoneAction)
			end,
			skipUnifiedLogging = true,
		},
		[SduiActionType.RefreshOmniRecommendationFeedItem] = {
			lazyHandler = function()
				return require(ServerDrivenUi.Actions.SduiRefreshOmniRecommendationFeedItemAction)
			end,
			skipUnifiedLogging = false,
		},
		[SduiActionType.RefreshHome] = if FFlagLuaAppSduiHomePageSupport
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiRefreshHomeAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.RefreshChartsSortDetail] = if FFlagSduiChartsSortDetailGenreFilter
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiRefreshChartsSortDetailAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.RefreshSearchResultsGuidedPill] = if FFlagSduiSearchGuidedPills
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiRefreshSearchResultsGuidedPillAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.PinExperienceShortcut] = if FFlagSduiPinShortcutAction
			then {
				lazyHandler = function()
					return require(ServerDrivenUi.Actions.SduiPinShortcutAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,
	}

	getSduiActionHandlerRegistry().registerActionHandlerConfigs(v)
end

return registerDiscoveryActions