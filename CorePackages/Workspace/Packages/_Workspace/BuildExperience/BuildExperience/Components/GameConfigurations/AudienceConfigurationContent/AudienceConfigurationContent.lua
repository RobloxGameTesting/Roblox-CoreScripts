local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local ExperienceQuestionnaire = require(parent.DataHydration.ExperienceQuestionnaire)
local UniverseActivation = require(parent.DataHydration.UniverseActivation)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local ContentMaturityUtils = require(BuildExperience.utils.ContentMaturityUtils)
local GameConfigurationActions = require(BuildExperience.utils.GameConfigurationActions)
local formatError = require(BuildExperience.utils.formatError)
local refreshPublishEligibility = require(BuildExperience.utils.refreshPublishEligibility)
local refreshAdCampaignEligibility = require(BuildExperience.utils.refreshAdCampaignEligibility)
local FFlagEnableBuildAdPromotion = require(BuildExperience.Flags.FFlagEnableBuildAdPromotion)
local FFlagBuildExperienceActionOutcomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceActionOutcomeTelemetry)
local ConfigurationActionTelemetry = require(BuildExperience.Telemetry.ConfigurationActionTelemetry)

local Debug = CreatorAgentChat.debug
local Action = ConfigurationActionTelemetry.Action
local FailureReason = ConfigurationActionTelemetry.FailureReason
local Stage = ConfigurationActionTelemetry.Stage

local Icon = Foundation.Icon
local List = Foundation.List
local Popover = Foundation.Popover
local RadioGroup = Foundation.RadioGroup
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local Radius = Foundation.Enums.Radius
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens

local PrivacyType = UniverseConfiguration.PrivacyType

local dict = {
	[PrivacyType.Private] = "Private",
	[PrivacyType.FriendsOnly] = "Friends",
	[PrivacyType.Public] = "Public",
}

local defineFastInt = game:DefineFastInt("BuildExperienceAudienceTooltipMaxWidth", 220)

local function getSelectedAudience(audiences) -- 1 equivalent call inferred from this helper
	if audiences ~= nil then
		return dict[UniverseConfiguration.getPrivacyTypeForAudiences(audiences)]
	end
	return nil
end

local toAudiences = {}
toAudiences.Private = PrivacyType.Private
toAudiences.Friends = PrivacyType.FriendsOnly
toAudiences.Public = PrivacyType.Public

local function getAudienceChangeParameters(configurationData, kind: string) -- 3 equivalent calls inferred from this helper
	local audiences = if configurationData ~= nil then configurationData.audiences else nil
	return {
		fromAudience =
			if audiences ~= nil then UniverseConfiguration.getPrivacyTypeForAudiences(audiences) else "unknown",

		toAudience = toAudiences[kind],
	}
end

local function isVisibilityAudience(audience): boolean -- 1 equivalent call inferred from this helper
	return audience == UniverseActivation.Audience.Public or audience == UniverseActivation.Audience.Friends
end

local function getAudiencesForValue(kind: string, audiences)
	local audiences2 = {}
	for _, audience in audiences do
		if not isVisibilityAudience(audience) then -- inferred equivalent call
			table.insert(audiences2, audience)
		end
	end

	if kind == "Public" then
		table.insert(audiences2, UniverseActivation.Audience.Public)
	elseif kind == "Friends" then
		table.insert(audiences2, UniverseActivation.Audience.Friends)
	end

	return audiences2
end

local function AudienceRow(props)
	local callback = React.useCallback(function()
		props.onActivated(props.value)
	end, { props.onActivated, props.value })
	local testId = `{props.testId}-row-{string.lower(props.value)}`

	local lock
	if props.isLocked then
		lock = React.createElement(Icon, {
			LayoutOrder = 1,
			name = IconName.LockClosed,
			ref = props.lockIconRef,
			size = IconSize.Small,
			tag = "auto-xy content-default",
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		onActivated = if props.isDisabled then nil else callback,
		tag = "size-full-0 auto-y radius-medium",
		testId = `{testId}-button`,
	}, {
		ListItem = React.createElement(List.Item, {
			LayoutOrder = props.LayoutOrder,
			title = props.title,
			trailing = React.createElement(
				View,
				{ tag = "row align-y-center gap-medium auto-xy" },
				{
					Lock = lock,
					Radio = React.createElement(RadioGroup.Item, {
						LayoutOrder = 2,
						isDisabled = props.isDisabled or props.isLocked,
						label = "",
						size = InputSize.Medium,
						testId = `{testId}-radio`,
						value = props.value,
					}),
				}
			),
			testId = testId,
		}),
	})
end

local function getSelectedAudienceFromState(state: string?, isAudiencesReady: boolean, configurationData) -- 1 equivalent call inferred from this helper
	if state ~= nil then
		return state
	end

	if isAudiencesReady then
		return getSelectedAudience(configurationData.audiences) -- inferred equivalent call
	end
	return nil
end

local function getUniverseActivationStore(p)
	return UniverseActivation.getUniverseActivationStore(p)
end

local function getQuestionnaireStore(p)
	return ExperienceQuestionnaire.getExperienceQuestionnaireStore(p)
end

local function getUniverseConfigurationStore(p)
	return UniverseConfiguration.getUniverseConfigurationStore(p)
end

local function useAudienceStores()
	local universeActivationStore = SignalsReact.useSignalState(getUniverseActivationStore)
	local questionnaireStore = SignalsReact.useSignalState(getQuestionnaireStore)
	local universeConfigurationStore = SignalsReact.useSignalState(getUniverseConfigurationStore)

	return {
		universeActivationStore = universeActivationStore,
		questionnaireStore = questionnaireStore,
		universeConfigurationStore = universeConfigurationStore,
	}
end

local function useAudienceData(universeId: number, universeActivationStore, universeConfigurationStore, state: string?)
	local fetchConfiguration = React.useMemo(function()
		return universeConfigurationStore.getAndFetchConfiguration(universeId)
	end, { universeId, universeConfigurationStore })
	local isConfigurationRefreshPending, setIsConfigurationRefreshPending = React.useState(true)

	React.useEffect(function()
		local flag = true
		setIsConfigurationRefreshPending(true)

		universeConfigurationStore.refreshConfiguration(universeId)
			:catch(function(err)
				Debug.log("warn", "AudienceConfigurationContent configuration refresh failed", {
					errorMessage = formatError(err),
					universeId = universeId,
				})
			end)
			:finally(function()
				if flag then
					setIsConfigurationRefreshPending(false)
				end
			end)

		return function()
			flag = false
		end
	end, { universeConfigurationStore, universeId })

	local configurationData = SignalsReact.useSignalState(fetchConfiguration.data)
	local signalState = SignalsReact.useSignalState(fetchConfiguration.status)

	local isAudiencesReady = signalState == "Ready" and configurationData ~= nil

	local fetchEligibility = React.useMemo(function()
		return universeActivationStore.getAndFetchEligibility(universeId)
	end, { universeActivationStore, universeId })
	local signalState2 = SignalsReact.useSignalState(fetchEligibility.status)

	local contentUnrated = ContentMaturityUtils.isContentUnrated(universeId)
	local sealBroken = ContentMaturityUtils.isSealBroken(universeId)
	local lockReason
	if contentUnrated then
		lockReason = sealBroken and "RatingRequired" or "PublishRequired"
	end

	return {
		configurationData = configurationData,
		isAudiencesReady = isAudiencesReady,
		isConfigurationRefreshPending = isConfigurationRefreshPending,
		isEligibilityResolved = signalState2 == "Ready" or signalState2 == "Failed",
		isNonPrivateLocked = lockReason ~= nil,

		lockReason = lockReason,
		selectedAudience = getSelectedAudienceFromState(state, isAudiencesReady, configurationData), -- inferred equivalent call
	}
end

local function useQuestionnaireHandler(universeId: number, questionnaireStore)
	local localization = useLocalization({
		creatorHub = LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB,
	})
	local creatorHub = localization.creatorHub
	local openWebView = useOpenWebView()

	local callback = React.useCallback(function()
		refreshPublishEligibility(universeId)
	end, { questionnaireStore, universeId })

	return React.useCallback(function(p)
		if FFlagBuildExperienceActionOutcomeTelemetry then
			ConfigurationActionTelemetry.sendClick(
				Action.UpdateRating,
				{ universeId = universeId },
				if p ~= nil then p.context else nil
			)
		end
		openWebView(
			GameConfigurationActions.getExperienceQuestionnaireUrl(universeId),
			creatorHub,
			callback
		)
	end, { creatorHub, openWebView, callback, universeId })
end

local function cancelEligibilityRecheck(ref) -- 2 equivalent calls inferred from this helper
	local current = ref.current
	ref.current = nil
	if current ~= nil then
		current:cancel()
	end
end

local function useAudienceController(universeId: number)
	local audienceStores = useAudienceStores()
	local state, setState = React.useState(nil)
	local isMutationPending, setIsMutationPending = React.useState(false)

	local ref = React.useRef(nil)
	local ref2 = ref
	React.useEffect(function()
		return function()
			cancelEligibilityRecheck(ref) -- inferred equivalent call
		end
	end, { ref, universeId })

	local tooltipTarget, setTooltipTarget = React.useState(nil)
	local onTooltipPressedOutside = React.useCallback(function()
		setTooltipTarget(nil)
	end, {})

	local audienceData = useAudienceData(
		universeId,
		audienceStores.universeActivationStore,
		audienceStores.universeConfigurationStore,
		state
	)
	local handleQuestionnaire = useQuestionnaireHandler(universeId, audienceStores.questionnaireStore)

	local configurationData = audienceData.configurationData
	local isAudiencesReady = audienceData.isAudiencesReady
	local isConfigurationRefreshPending = audienceData.isConfigurationRefreshPending
	local isEligibilityResolved = audienceData.isEligibilityResolved
	local isNonPrivateLocked = audienceData.isNonPrivateLocked
	local v = not isAudiencesReady or isMutationPending or isConfigurationRefreshPending

	local handleAudienceActivated = React.useCallback(
		function(kind: string)
			local function showLockedTooltip() -- 2 equivalent calls inferred from this helper
				setTooltipTarget(function(p)
					return if p ~= kind then kind else nil
				end)
			end

			local function applyAudienceChange()
				if v then
					return
				end

				local audiences = getAudiencesForValue(kind, configurationData.audiences)

				setTooltipTarget(nil)
				setState(kind)
				setIsMutationPending(true)

				audienceStores.universeActivationStore.setAudiences(universeId, audiences)
					:andThen(function(p)
						GameConfigurationActions.updateCachedAudience(universeId, p.audiences)
						if FFlagBuildExperienceActionOutcomeTelemetry then
							ConfigurationActionTelemetry.sendSuccess(
								Action.AudienceChange,
								{ universeId = universeId },
								nil,
								getAudienceChangeParameters(configurationData, kind) -- inferred equivalent call
							)
						end
						audienceStores.universeActivationStore.activate(universeId)
							:andThen(function()
								if FFlagEnableBuildAdPromotion then
									refreshAdCampaignEligibility(universeId)
								end
							end)
							:catch(function(err)
								Debug.log(
									"warn",
									"AudienceConfigurationContent activate after audience update failed",
									{
										errorMessage = formatError(err),
										universeId = universeId,
									}
								)
								setState(nil)
							end)
							:finally(function()
								setIsMutationPending(false)
							end)
					end)
					:catch(function(err)
						Debug.log("warn", "AudienceConfigurationContent set audiences failed", {
							errorMessage = formatError(err),
							universeId = universeId,
						})
						if FFlagBuildExperienceActionOutcomeTelemetry then
							ConfigurationActionTelemetry.sendFailure(
								Action.AudienceChange,
								{ universeId = universeId },
								{ reason = FailureReason.RequestFailed, stage = Stage.SetAudience, error = err },
								nil,
								getAudienceChangeParameters(configurationData, kind) -- inferred equivalent call
							)
						end
						setState(nil)
						setIsMutationPending(false)
					end)
			end
			local v2 = isNonPrivateLocked and kind ~= "Private"
			if v2 then
				showLockedTooltip() -- inferred equivalent call
			end

			if v then
				return
			end
			if not v2 then
				setIsMutationPending(true)
			end

			local ref = ref2
			cancelEligibilityRecheck(ref) -- inferred equivalent call

			if kind == "Private" then
				applyAudienceChange()
				return
			end

			if not v2 then
				setState(kind)
			end

			local current = audienceStores.universeActivationStore.refreshEligibility(universeId)
			ref.current = current

			current:catch(function(err)
				if ref.current == current then
					Debug.log("warn", "AudienceConfigurationContent eligibility recheck failed", {
						errorMessage = formatError(err),
						universeId = universeId,
					})
				end
			end)
				:finally(function()
					if ref.current ~= current then
						return
					end
					ref.current = nil

					if ContentMaturityUtils.isContentUnrated(universeId) then
						if not v2 then
							if FFlagBuildExperienceActionOutcomeTelemetry then
								ConfigurationActionTelemetry.sendFailure(
									Action.AudienceChange,
									{ universeId = universeId },
									{
										reason = FailureReason.ContentUnrated,
										stage = Stage.RefreshEligibility,
										error = nil,
									},
									nil,
									getAudienceChangeParameters(configurationData, kind) -- inferred equivalent call
								)
							end
							setState(nil)
							setIsMutationPending(false)
							showLockedTooltip() -- inferred equivalent call
						end
						return
					end

					applyAudienceChange()
				end)
		end,
		{
			configurationData,
			ref2,
			v,
			isEligibilityResolved,
			isNonPrivateLocked,
			audienceStores.universeActivationStore,
			audienceStores.universeConfigurationStore,
			universeId,
		}
	)

	return {
		handleAudienceActivated = handleAudienceActivated,
		handleQuestionnaire = handleQuestionnaire,
		isMutationPending = isMutationPending,
		isNonPrivateLocked = audienceData.isNonPrivateLocked,
		lockReason = audienceData.lockReason,
		onTooltipPressedOutside = onTooltipPressedOutside,
		selectedAudience = audienceData.selectedAudience,
		tooltipTarget = tooltipTarget,
	}
end

local function AudienceHeader()
	local localization = useLocalization({
		body = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_BODY,
		title = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PAGE_TITLE,
	})
	local body = localization.body
	local title = localization.title

	return React.createElement(
		View,
		{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y" },
		{
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = title,
				tag = "size-full-0 auto-y text-title-large text-align-x-left content-default",
			}),
			Body = React.createElement(Text, {
				LayoutOrder = 2,
				Text = body,
				tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
			}),
		}
	)
end

local function AudienceList(props)
	local localization = useLocalization({
		friends = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_FRIENDS,
		private = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PRIVATE,
		public = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PUBLIC,
	})
	local friends = localization.friends
	local private = localization.private
	local public = localization.public
	local onValueChanged = React.useCallback(function(p: string)
		props.onAudienceActivated(p)
	end, { props.onAudienceActivated })

	return React.createElement(RadioGroup.Root, {
		LayoutOrder = 2,
		onValueChanged = onValueChanged,
		Selectable = false,
		tag = "size-full-0 auto-y",
		value = if props.selectedAudience ~= nil then props.selectedAudience else "",
	}, {
		List = React.createElement(List.Root, {
			hasDivider = { hasDivider = true, isInset = false },
			isContained = true,

			size = InputSize.Medium,
			testId = `{props.testId}-list`,
		}, {
			Private = React.createElement(AudienceRow, {
				LayoutOrder = 1,
				isDisabled = props.isDisabled,
				isLocked = false,
				lockIconRef = nil,
				onActivated = props.onAudienceActivated,
				testId = props.testId,
				title = private,
				value = "Private",
			}),
			Friends = React.createElement(AudienceRow, {
				LayoutOrder = 2,
				isDisabled = props.isDisabled,
				isLocked = props.isNonPrivateLocked,
				lockIconRef = props.friendsLockIconRef,
				onActivated = props.onAudienceActivated,
				testId = props.testId,
				title = friends,
				value = "Friends",
			}),
			Public = React.createElement(AudienceRow, {
				LayoutOrder = 3,
				isDisabled = props.isDisabled,
				isLocked = props.isNonPrivateLocked,
				lockIconRef = props.publicLockIconRef,
				onActivated = props.onAudienceActivated,
				testId = props.testId,
				title = public,
				value = "Public",
			}),
		}),
	})
end

local function EligibilityTooltip(props)
	local localization = useLocalization({
		notEligible = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_NOT_ELIGIBLE,
		notEligibleDescription = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_NOT_ELIGIBLE_DESCRIPTION,
		publishRequired = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PUBLISH_REQUIRED,
		publishRequiredDescription = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PUBLISH_REQUIRED_DESCRIPTION,
	})
	local notEligible = localization.notEligible
	local notEligibleDescription = localization.notEligibleDescription
	local publishRequired = localization.publishRequired
	local publishRequiredDescription = localization.publishRequiredDescription
	local tokens = useTokens()
	local scaledValue = useScaledValue(defineFastInt)
	local isPublishRequired = props.lockReason == "PublishRequired"
	local text = if isPublishRequired then publishRequired else notEligible
	local text2 = if isPublishRequired then publishRequiredDescription else notEligibleDescription

	local testId
	if isPublishRequired then
		testId = `{props.testId}-eligibility-tooltip--publish`
	else
		testId = `{props.testId}-eligibility-tooltip--not-eligible`
	end

	return React.createElement(Popover.Root, {
		isOpen = props.isOpen,
		testId = `{props.testId}-eligibility-tooltip`,
	}, {
		Anchor = React.createElement(Popover.Anchor, { anchorRef = props.anchorRef }),
		Content = React.createElement(Popover.Content, {
			align = PopoverAlign.Center,
			backgroundStyle = tokens.Color.System.Contrast,
			hasArrow = true,
			onPressedOutside = props.onPressedOutside,
			radius = Radius.Small,
			selectionGroup = false,
			side = PopoverSide.Left,
		}, {
			Layout = React.createElement(View, {
				tag = "col gap-xsmall auto-xy padding-x-small padding-y-small",
				sizeConstraint = {
					MaxSize = Vector2.new(scaledValue, math.huge),
				},
				testId = testId,
			}, {
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = text,
					tag = "auto-xy text-title-small text-wrap text-align-x-left content-inverse-emphasis",
					testId = `{props.testId}-eligibility-tooltip--header`,
				}),
				Text = React.createElement(Text, {
					LayoutOrder = 2,
					Text = text2,
					tag = "auto-xy text-body-small text-wrap text-align-x-left content-inverse-default",
					testId = `{props.testId}-eligibility-tooltip--text`,
				}),
			}),
		}),
	})
end

local function EligibilityBanner(props)
	local localization = useLocalization({
		banner = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_BANNER,
	})
	local banner = localization.banner

	return React.createElement(View, {
		LayoutOrder = 3,
		onActivated = props.onActivated,
		stateLayer = {},
		tag = "row align-y-center gap-small size-full-0 auto-y padding-medium radius-medium bg-shift-200",
		testId = `{props.testId}-eligibility-banner`,
	}, {
		Lock = React.createElement(Icon, {
			LayoutOrder = 1,
			name = IconName.LockClosed,
			size = IconSize.Small,
			tag = "auto-xy content-emphasis",
		}),
		Text = React.createElement(Text, {
			LayoutOrder = 2,
			Text = banner,
			tag = "fill auto-y text-body-small text-align-x-left text-truncate-end content-emphasis",
		}),
		ExternalLink = React.createElement(Icon, {
			LayoutOrder = 3,
			name = IconName.ArrowUpRightFromSquare,
			size = IconSize.Small,
			tag = "auto-xy content-emphasis",
		}),
	})
end

local function AudienceConfigurationContent(props)
	local testId = props.testId or "audience-configuration-content"
	local audienceController = useAudienceController(props.universeId)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local anchorRef = if audienceController.tooltipTarget == "Public" then ref2 else ref

	local isRatingRequired = audienceController.isNonPrivateLocked and audienceController.lockReason == "RatingRequired"
	local handleQuestionnaire = audienceController.handleQuestionnaire

	local onActivated = if FFlagBuildExperienceActionOutcomeTelemetry
		then React.useCallback(function()
			handleQuestionnaire({ context = ConfigurationActionTelemetry.Context.AudienceBanner })
		end, { handleQuestionnaire })
		else handleQuestionnaire

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-medium size-full-0 auto-y padding-y-large",
		testId = testId,
	}, {
		Header = React.createElement(AudienceHeader),
		List = React.createElement(AudienceList, {
			friendsLockIconRef = ref,
			isDisabled = audienceController.isMutationPending,
			isNonPrivateLocked = audienceController.isNonPrivateLocked,
			onAudienceActivated = audienceController.handleAudienceActivated,
			publicLockIconRef = ref2,
			selectedAudience = audienceController.selectedAudience,
			testId = testId,
		}),
		Tooltip = React.createElement(EligibilityTooltip, {
			anchorRef = anchorRef,
			isOpen = audienceController.tooltipTarget ~= nil,
			lockReason = audienceController.lockReason,
			onPressedOutside = audienceController.onTooltipPressedOutside,
			testId = testId,
		}),
		ContextBanner = if isRatingRequired
			then React.createElement(EligibilityBanner, {
				onActivated = onActivated,
				testId = testId,
			})
			else nil,
	})
end

return AudienceConfigurationContent