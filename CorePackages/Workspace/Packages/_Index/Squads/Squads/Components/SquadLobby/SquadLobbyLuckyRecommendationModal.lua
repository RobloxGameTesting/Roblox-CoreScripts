local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local dependencies = require(Squads.dependencies)
local React = dependencies.React
local Foundation = dependencies.Foundation
local LuauPolyfill = dependencies.LuauPolyfill
local useSelector = dependencies.Hooks.useSelector
local useDispatch = dependencies.Hooks.useDispatch
local useLocalization = dependencies.Hooks.useLocalization

local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local IconSize = Foundation.Enums.IconSize
local ProgressShape = Foundation.Enums.ProgressShape
local ProgressSize = Foundation.Enums.ProgressSize
local Button = Foundation.Button
local Dialog = Foundation.Dialog
local Icon = Foundation.Icon
local Image = Foundation.Image
local OverlayProvider = Foundation.OverlayProvider
local Progress = Foundation.Progress
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local ReactOtter = require(parent.ReactOtter)

local getRbxthumbWithTypeSizeAndOptions = require(parent.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions
local constants = require(parent.UserLib).Utils.Constants

local CreateExperienceInvite = require(Squads.Thunks.CreateExperienceInvite)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local Enums = require(parent.SquadsCore.Enums)
local SquadExperienceInviteSource = Enums.SquadExperienceInviteSource
local SquadLuckyRecommendationPhase = Enums.SquadLuckyRecommendationPhase
local Hooks = require(parent.SquadsCore.Hooks)
local useLuckyRecommendation = Hooks.useLuckyRecommendation
local useLuckyRecommendationAnalytics = Hooks.useLuckyRecommendationAnalytics
local useIsExperienceInviteRetryBlocked = Hooks.useIsExperienceInviteRetryBlocked
local fFlagUseSignalsForSquadExperienceInvite = dependencies.SharedFlags.FFlagUseSignalsForSquadExperienceInvite
local GetSquadExperienceInviteStore = require(parent.SquadsCore.Stores).GetSquadExperienceInviteStore
local useSignalState = require(parent.SignalsReact).useSignalState
local EventNames = require(parent.SquadsCore.EventNames)

local SQUAD_LOBBY_MODAL_DISPLAY_ORDER = require(Squads.Common.Constants).SQUAD_LOBBY_MODAL_DISPLAY_ORDER

local function SquadLobbyLuckyRecommendationModal(props)
	local tokens = useTokens()
	local dispatch = useDispatch()

	local size_300 = tokens.Size.Size_300
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local luckyRecommendation = useLuckyRecommendation()
	local state = luckyRecommendation.state
	local actions = luckyRecommendation.actions

	local sessionId = props.sessionId
	local luckyRecommendationAnalytics = useLuckyRecommendationAnalytics(sessionId)

	local localization = useLocalization({
		rollingTitle = "Feature.Squads.Label.LuckyRecommendationRolling",
		rollingSubtitle = "Feature.Squads.Description.LuckyRecommendationRolling",
		revealedTitle = "Feature.Squads.Label.LuckyRecommendationRevealed",
		revealedSubtitle = "Feature.Squads.Description.LuckyRecommendationRevealed",
		errorTitle = "CommonUI.Messages.Response.SomethingWentWrong",
		joinText = "Feature.Squads.Action.JoinWithParty",
		cancelText = "CommonUI.Controls.Action.Cancel",
		retryText = "Feature.Squads.Action.Retry",
	})

	local phase = state.phase
	local isRolling = phase == SquadLuckyRecommendationPhase.Rolling
	local isRevealed = phase == SquadLuckyRecommendationPhase.Revealed
	local v = isRevealed or phase == SquadLuckyRecommendationPhase.Errored
	local recommendation = if state.phase == SquadLuckyRecommendationPhase.Revealed then state.recommendation else nil
	local universeId = recommendation and recommendation.universeId
	local rootPlaceId = recommendation and recommendation.rootPlaceId
	local rbxthumb
	if universeId ~= nil then
		rbxthumb = getRbxthumbWithTypeSizeAndOptions(
			tostring(universeId),
			constants.RbxthumbTypes.GameIcon,
			150,
			false
		)
	end

	local callback = React.useCallback(function(p)
		return p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquad and p.Squad.Squad.currentSquad.squadId
	end, {})
	local result = useSelector(callback)

	local callback2 = React.useCallback(function(p)
		return p.Squad and p.Squad.Squad and p.Squad.Squad.currentExperienceInvite
	end, {})

	local isActionDisabled
	if fFlagUseSignalsForSquadExperienceInvite then
		isActionDisabled = useSignalState(GetSquadExperienceInviteStore(false).getHasCurrentExperienceInvite)
	else
		isActionDisabled = useSelector(callback2) ~= nil
	end
	local isExperienceInviteRetryBlocked = useIsExperienceInviteRetryBlocked(result)

	local callback3 = React.useCallback(function()
		luckyRecommendationAnalytics.fire(EventNames.LuckyRecommendationDismissed, {
			phaseAtDismiss = phase,
		})
		props.onClose()
	end, { luckyRecommendationAnalytics, phase, props.onClose })

	local callback4 = React.useCallback(function()
		luckyRecommendationAnalytics.fire(EventNames.LuckyRecommendationRerolled, {
			phaseAtReroll = phase,
		})
		actions.startRoll(result, false)
	end, { actions.startRoll, result, luckyRecommendationAnalytics, phase })

	local onAction = React.useCallback(function()
		local context = luckyRecommendationAnalytics.getContext()
		luckyRecommendationAnalytics.fire(EventNames.LuckyRecommendationJoinTapped, {
			rootPlaceId = rootPlaceId,
		})
		if rootPlaceId == nil then
			return
		end
		dispatch(
			CreateExperienceInvite(
				tostring(rootPlaceId),
				squadExternalContract,
				SquadExperienceInviteSource.LuckyRecommendation
			)
		):andThen(function(experienceInviteId: string)
			if experienceInviteId then
				luckyRecommendationAnalytics.fire(EventNames.LuckyRecommendationExperienceInviteCreated, {
					pickRequestId = context.pickRequestId,
					revealType = context.revealType,
					rootPlaceId = rootPlaceId,
					experienceInviteId = experienceInviteId,
				})
			end
		end)
	end, { dispatch, rootPlaceId, squadExternalContract, luckyRecommendationAnalytics })

	React.useLayoutEffect(function()
		actions.startRoll(result, true)
	end, { actions.startRoll, result })

	React.useEffect(function()
		if phase ~= SquadLuckyRecommendationPhase.Rolling then
			return
		end
		local result = setTimeout(actions.endRoll, 1000)
		return function()
			clearTimeout(result)
		end
	end, { phase, actions.endRoll })

	React.useEffect(function()
		return function()
			actions.cancelFetch()
		end
	end, { actions.cancelFetch })

	React.useEffect(function()
		if phase == SquadLuckyRecommendationPhase.Revealed then
			luckyRecommendationAnalytics.fire(EventNames.LuckyRecommendationRevealShown, {
				universeId = universeId,
			})
		elseif phase == SquadLuckyRecommendationPhase.Errored then
			luckyRecommendationAnalytics.fire(EventNames.LuckyRecommendationErrorShown, {
				errorType = state.error,
			})
		end
	end, { phase, luckyRecommendationAnalytics, state, universeId })

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	React.useEffect(function()
		if isRolling then
			fn(ReactOtter.ease(100, {
				duration = 1,
				easingStyle = Enum.EasingStyle.Quad,
				startingValue = 0,
			}))
		elseif v then
			fn(ReactOtter.ease(100, { duration = 0 }))
		end
	end, { isRolling, v, fn })

	local v2
	if isRevealed then
		v2 = {
			title = localization.revealedTitle,
			subtitle = localization.revealedSubtitle,
			actionText = localization.joinText,
			onAction = onAction,
			isActionDisabled = isActionDisabled or isExperienceInviteRetryBlocked,
		}
	elseif not v then
		v2 = {
			title = localization.rollingTitle,
			subtitle = localization.rollingSubtitle,
			actionText = localization.cancelText,
			onAction = callback3,
		}
	else
		v2 = {
			title = localization.errorTitle,
			actionText = localization.retryText,
			onAction = callback4,
		}
	end

	local children = {}

	children.Title = React.createElement(Text, {
		tag = "size-full-0 auto-y text-heading-small text-align-x-left content-emphasis",
		LayoutOrder = 1,
		Text = v2.title,
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lucky-recommendation-dialog--title" or nil,
	})

	if v2.subtitle ~= nil then
		children.Subtitle = React.createElement(Text, {
			tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
			LayoutOrder = 2,
			Text = v2.subtitle,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lucky-recommendation-dialog--subtitle"
				or nil,
		})
	end

	local children2 = {}

	children2.Header = React.createElement(
		View,
		{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 1 },
		children
	)

	if recommendation then
		children2.GameResult = React.createElement(
			View,
			{
				tag = "row align-y-center gap-medium size-full-0 auto-y padding-large stroke-standard stroke-position-inner stroke-default radius-medium bg-surface-200",
				LayoutOrder = 2,
			},
			{
				Thumbnail = if rbxthumb
					then React.createElement(Image, {
						tag = "radius-small",
						LayoutOrder = 1,
						Image = rbxthumb,
						Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-lucky-recommendation-dialog--game-thumbnail"
							or nil,
					})
					else nil,

				GameInfo = React.createElement(View, {
					tag = "col align-y-center fill",
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
				}, {
					GameName = React.createElement(Text, {
						tag = "size-full-0 auto-y text-title-medium text-no-wrap text-align-x-left text-truncate-end content-emphasis",
						LayoutOrder = 1,
						Text = recommendation.universeName,
						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-lucky-recommendation-dialog--game-name"
							or nil,
					}),
				}),
			}
		)
	end

	if not v then
		children2.ProgressBar = React.createElement(View, {
			tag = "row align-y-center size-full-0",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_500),
		}, {
			Bar = React.createElement(Progress, {
				shape = ProgressShape.Bar,
				size = ProgressSize.Medium,
				value = animatedBinding,
				width = UDim.new(1, 0),
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lucky-recommendation-dialog--progress"
					or nil,
			}),
		})
	end

	return (React.createElement(OverlayProvider, { DisplayOrder = SQUAD_LOBBY_MODAL_DISPLAY_ORDER }, {
		Dialog = React.createElement(Dialog.Root, {
			onClose = callback3,
			size = DialogSize.Small,
			hasBackdrop = props.hasBackdrop == nil or props.hasBackdrop,
			disablePortal = props.disablePortal ~= nil and props.disablePortal,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lucky-recommendation-dialog" or nil,
		}, {
			Content = React.createElement(
				View,
				{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
				{
					Main = React.createElement(View, {
						tag = "col size-full-0 auto-y",
						padding = {
							top = UDim.new(0, size_300 + tokens.Size.Size_200),
						},
					}, {
						Body = React.createElement(
							View,
							{ tag = "col gap-large size-full-0 auto-y padding-bottom-large", LayoutOrder = 1 },
							children2
						),

						ActionButton = React.createElement(Button, {
							LayoutOrder = 2,
							onActivated = v2.onAction,
							text = v2.actionText,
							variant = ButtonVariant.Standard,
							width = UDim.new(1, 0),
							isDisabled = v2.isActionDisabled,
							testId = FFlagSquadsEnableFoundationTestIds
								and "--social-squad-lucky-recommendation-dialog--action-button"
								or nil,
						}),
					}),

					ResetButton = if isRevealed
						then React.createElement(View, {
							tag = "row align-x-center align-y-center auto-xy padding-small radius-circle clip bg-over-media-100",
							onActivated = callback4,
							Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, -tokens.Size.Size_1000, 0, size_300),
							ZIndex = 2,
							testId = FFlagSquadsEnableFoundationTestIds
								and "--social-squad-lucky-recommendation-dialog--reroll-button"
								or nil,
						}, {
							Icon = React.createElement(Icon, {
								name = "arrow-spin-clockwise",
								size = IconSize.Small,
								style = tokens.Color.Content.Emphasis,
							}),
						})
						else nil,
				}
			),
		}),
	}))
end

return SquadLobbyLuckyRecommendationModal