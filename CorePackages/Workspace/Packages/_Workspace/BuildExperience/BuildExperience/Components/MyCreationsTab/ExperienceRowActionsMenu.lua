local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local ArchiveGameDialog = require(BuildExperience.Components.GameConfigurations.ArchiveGameDialog)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local ExperienceShareOverlays = require(BuildExperience.Components.ShareAudience.ExperienceShareOverlays)
local createBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local useArchiveGameFlow = require(BuildExperience.utils.useArchiveGameFlow)
local useClosableFocusRoot = require(BuildExperience.utils.useClosableFocusRoot)
local useExperienceShareFlow = require(BuildExperience.utils.useExperienceShareFlow)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local FFlagBuildExperiencePrivateInvites = require(BuildExperience.Flags.FFlagBuildExperiencePrivateInvites)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceHomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceHomeTelemetry)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local Menu = Foundation.Menu
local useScaledValue = Foundation.Hooks.useScaledValue
local InputSize = Foundation.Enums.InputSize
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local PrivacyType = UniverseConfiguration.PrivacyType

local function getTelemetryGranularity(target) -- 2 equivalent calls inferred from this helper
	return {
		universeId = target.universeId,
		placeId = target.placeId,
		conversationId = target.sessionId,
	}
end

local function ExperienceRowActionsMenu(props)
	local localization = useLocalization({
		archiveGame = LocalizationStrings.GAME_CONFIGURATION_ARCHIVE_GAME,
		publish = LocalizationStrings.BUILD_MENU_PUBLISH,
		settings = LocalizationStrings.BUILD_MENU_SETTINGS,
		share = LocalizationStrings.BUILD_MENU_SHARE,
	})
	local archiveGame = localization.archiveGame
	local publish = localization.publish
	local settings = localization.settings
	local share = localization.share
	local scaledValue = useScaledValue(216)
	local target = props.target
	local experienceShareFlow = useExperienceShareFlow(
		if target ~= nil then target.universeId else nil,
		if target ~= nil then target.placeId else nil
	)
	local archiveGameFlow = useArchiveGameFlow({ context = "games_list" })
	local canPublish = true
	local canEdit = true
	if FFlagBuildCheckGamePermissions then
		local gamePermissions = useGamePermissions({
			universeId = if target ~= nil then target.universeId else nil,
		})
		canPublish = gamePermissions.canPublish
		canEdit = gamePermissions.canEdit
	end

	local isDisabled = experienceShareFlow.audience == nil
		or experienceShareFlow.audience == PrivacyType.Private and not FFlagBuildExperiencePrivateInvites

	local anchorRef = React.useMemo(function()
		return { current = props.anchor }
	end, { props.anchor })

	local v = FFlagBuildExperienceSuggestedContentRating
		and props.hasPublishAttention == true
		and canPublish
		and canEdit

	local items = React.useMemo(
		function()
			return {
				{
					id = "publish",
					text = publish,
					isDisabled = not canPublish,
					trailing = if v
						then {
							type = "StatusIndicator",
							variant = StatusIndicatorVariant.Emphasis,
						}
						else nil,
				},

				{ id = "share", text = share, isDisabled = isDisabled },
				{ id = "settings", text = settings, isDisabled = not canEdit },
				{ id = "archive-game", text = archiveGame, isDisabled = not canEdit },
			}
		end,
		{
			archiveGame,
			canEdit,
			canPublish,
			v,
			isDisabled,
			publish,
			settings,
			share,
		}
	)

	local onClose = props.onClose
	local onOpenConfigurationPage = props.onOpenConfigurationPage
	local onShare = experienceShareFlow.onShare
	local requestArchive = archiveGameFlow.requestArchive
	local onActivated = React.useCallback(function(item)
		onClose()
		if target == nil then
			return
		end
		if FFlagBuildExperienceHomeTelemetry then
			sendBuildExperienceEvent("MY_CREATIONS_MENU_ITEM_CLICK", getTelemetryGranularity(target), { -- inferred equivalent call
				item = tostring(item),
			})
		end
		if item == "publish" then
			onOpenConfigurationPage("publish", target)
		elseif item == "share" then
			onShare()
		elseif item == "settings" then
			onOpenConfigurationPage("settings", target)
		elseif item == "archive-game" and target.universeId ~= nil then
			requestArchive(target.universeId)
		end
	end, { onClose, onOpenConfigurationPage, onShare, requestArchive, target })

	local isOpen = props.isOpen and target ~= nil and props.anchor ~= nil
	if FFlagBuildExperienceHomeTelemetry then
		React.useEffect(function()
			if isOpen and target ~= nil then
				sendBuildExperienceEvent("MY_CREATIONS_MENU_OPEN", getTelemetryGranularity(target)) -- inferred equivalent call
			end
		end, { isOpen, target })
	end

	local ref = useClosableFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isOpen = isOpen,
		onClose = onClose,
	})

	return React.createElement(React.Fragment, nil, {
		Menu = React.createElement(Menu, {
			ref = ref,
			isOpen = isOpen,
			items = items,
			anchorRef = anchorRef,
			side = PopoverSide.Bottom,
			align = if props.isAtPointer then PopoverAlign.Start else PopoverAlign.End,
			size = InputSize.Large,
			width = UDim.new(0, scaledValue),
			onActivated = onActivated,
			onPressedOutside = onClose,
			testId = "ExperienceRowActionsMenu",
		}),
		ShareOverlays = React.createElement(ExperienceShareOverlays, {
			activeDialog = experienceShareFlow.activeDialog,
			hasShareError = experienceShareFlow.hasShareError,
			onCancel = experienceShareFlow.onCancelDialog,
			onConfirmFriends = experienceShareFlow.onConfirmFriends,
			onConfirmPlaytesters = experienceShareFlow.onConfirmPlaytesters,
		}),
		ArchiveDialog = React.createElement(ArchiveGameDialog, {
			isOpen = archiveGameFlow.isOpen,
			onArchive = archiveGameFlow.confirm,
			onCancel = archiveGameFlow.cancel,
		}),
	})
end

return ExperienceRowActionsMenu