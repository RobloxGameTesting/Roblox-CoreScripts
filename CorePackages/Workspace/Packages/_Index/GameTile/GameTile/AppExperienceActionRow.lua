local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local IXPService = game:GetService("IXPService")
local Cryo = require(parent.Cryo)
local RoactServices = require(parent.RoactServices).RoactServices
local RoactServiceTags = require(parent.RoactServiceTags)
local AppSessionService = RoactServiceTags.AppSessionService
local RoactNetworking = RoactServiceTags.RoactNetworking
local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local t = require(parent.t)
local Foundation = require(parent.Foundation)
local ButtonSize = Foundation.Enums.ButtonSize
local UIBlox = require(parent.UIBlox)
local ExperienceActionRow = UIBlox.App.Tile.ExperienceActionRow
local Images = UIBlox.App.ImageSet.Images
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local MenuDirection = UIBlox.App.Menu.MenuDirection
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType
local withLocalization = require(parent.Localization).withLocalization
local GamePlayButton = require(parent.GamePlayButton)
local PlayButton = GamePlayButton.PlayButton
local PlayButtonStates = GamePlayButton.PlayButtonStates
local usePlayButtonState = GamePlayButton.usePlayButtonState
local useOnPlaySquadButtonCallback = GamePlayButton.useOnPlaySquadButtonCallback
local useOnPlayButtonCallback = GamePlayButton.useOnPlayButtonCallback
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local GameProductInfoRodux = require(parent.GameProductInfoRodux)
local GamesProductInfoReducer = GameProductInfoRodux.GamesProductInfoReducer
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local useUserExperiment = require(parent.RoactAppExperiment).useUserExperiment
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagDebugEnablePopForcePicker = require(parent.SharedFlags).FFlagDebugEnablePopForcePicker

local FFlagLuaAppEnablePlayableStateWhenLoading = require(parent.SharedFlags).FFlagLuaAppEnablePlayableStateWhenLoading

local FFlagLuaAppSupportDisablePlayableWhenLoading = require(parent.SharedFlags).FFlagLuaAppSupportDisablePlayableWhenLoading

local FFlagLuaAppDisablePlayableWhenLoadingForce = require(parent.SharedFlags).FFlagLuaAppDisablePlayableWhenLoadingForce
local FFlagLuaAppPlayButtonLoadingPrimary = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingPrimary
local FFlagLuaAppUnifyPlayButtonTile = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonTile
local FFlagLuaAppUnifyPlayButtonTileIxp = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonTileIxp
local FFlagLuaAppUnifyPlayButtonAllSurfacesIxp = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonAllSurfacesIxp
local getFFlagUIBloxUseFoundationButton = require(parent.SharedFlags).UIBlox.GetFFlagUIBloxUseFoundationButton

local FFlagLuaAppPlayButtonOptOutFoundationButton = require(parent.SharedFlags).FFlagLuaAppPlayButtonOptOutFoundationButton

local FFlagLuaAppPlayButtonLoadingDurationTelemetry = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingDurationTelemetry
local FFlagLuaAppTextOnlyPlayButton = require(parent.SharedFlags).FFlagLuaAppTextOnlyPlayButton
local FFlagLuaAppIconTextPlayButton = require(parent.SharedFlags).FFlagLuaAppIconTextPlayButton
local FFlagLuaAppUpdatePlayButtonText = require(parent.SharedFlags).FFlagLuaAppUpdatePlayButtonText
local FFlagLuaAppLogExposurePlayButtonUX = require(parent.SharedFlags).FFlagLuaAppLogExposurePlayButtonUX
local FFlagLuaAppPlayButtonPrivatePT = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePT

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

local defineFastFlag = game:DefineFastFlag("LuaAppFixAppExperienceActionRowLoadingState", false)

local GameTileExperimentation = require(GameTile.GameTileExperimentation)

local v = if FFlagLuaAppUnifyPlayButtonTile then 40 else nil
local AppExperienceActionRow = Roact.PureComponent:extend("AppExperienceActionRow")

AppExperienceActionRow.validateProps = t.strictInterface({
	universeId = t.string,
	launchExperienceEventContext = t.optional(t.string),
	referralSource = t.optional(t.string),
	launchSource = t.string,
	reportExperienceLaunched = t.optional(t.callback),
	entry = t.table,
	openGameDetails = t.callback,
	horizontalPadding = t.optional(t.number),
	verticalPadding = t.optional(t.number),
	height = t.optional(t.number),
	fetchDelayInSeconds = t.optional(t.number),
	index = t.optional(t.number),
	showButtonText = t.optional(t.boolean),
	width = if FFlagLuaAppUnifyPlayButtonTile then t.optional(t.UDim) else nil,
	placeIdOverride = t.optional(t.string),
	launchDataOverride = t.optional(t.string),
	hasShownCompleteIarcRating = if FFlagLuaAppPlayButtonShowedMaturityRating then t.optional(t.boolean) else nil,

	price = t.optional(t.number),
	centralOverlayType = t.optional(t.string),

	closeCentralOverlay = t.optional(t.callback),

	playButtonState = t.string,
	playabilityStatus = t.optional(t.table),
	onPlayButtonActivated = t.callback,
	onPlaySquadButtonActivated = t.optional(t.callback),

	sessionService = t.optional(t.union(t.Instance, t.table)),

	isUnifiedGameTileEnabled = t.optional(t.boolean),
	hasUnifiedPlayButtonIxp = if FFlagLuaAppUnifyPlayButtonAllSurfacesIxp then t.optional(t.boolean) else nil,
	unifyToUIBloxIxp = if FFlagLuaAppUnifyPlayButtonAllSurfacesIxp then t.optional(t.boolean) else nil,
})

local function modifyPlayButtonState(playButtonState) -- 1 equivalent call inferred from this helper
	if playButtonState == PlayButtonStates.Loading then
		return PlayButtonStates.Playable
	end

	return playButtonState
end

function AppExperienceActionRow:init()
	function self.onPlayPressed()
		if self:requiresPurchase() or self:requiresFiatPurchase() then
			self.props.openGameDetails()
		elseif self:isButtonEnabled() then
			SetGamePlaySession(self.props.sessionService, SessionType.StructuralIdentifier.GamePlayFromHoverTile, true)

			local reportExperienceLaunched
			if self.props.reportExperienceLaunched then
				reportExperienceLaunched = self.reportExperienceLaunched
			end

			self.props.onPlayButtonActivated(self.props.playButtonState, reportExperienceLaunched)
		end
	end

	function self.reportExperienceLaunched(entry: string?)
		if FFlagLuaAppUnifyPlayButtonTile then
			SetGamePlaySession(self.props.sessionService, SessionType.StructuralIdentifier.GamePlayFromHoverTile, true)
		end

		self.props.reportExperienceLaunched(
			self.props.entry,
			self.props.referralSource,
			self.props.launchSource,
			self.props.launchExperienceEventContext,
			self.props.index,
			entry
		)
	end
end

function AppExperienceActionRow:willUnmount()
	if GetFFlagIsSquadEnabled() and self.props.centralOverlayType == CentralOverlayType.GameDetailsSquad then
		self.props.closeCentralOverlay()
	end
end

function AppExperienceActionRow:render()
	if FFlagLuaAppUnifyPlayButtonTile then
		local isUnifiedGameTileEnabled = self.props.isUnifiedGameTileEnabled

		local v2 = FFlagLuaAppUnifyPlayButtonAllSurfacesIxp and self.props.hasUnifiedPlayButtonIxp
			or FFlagLuaAppUnifyPlayButtonTileIxp and GameTileExperimentation.getIsPlayButtonMigrationEnabled()

		if
			isUnifiedGameTileEnabled
			and (not FFlagLuaAppUnifyPlayButtonTileIxp and not FFlagLuaAppUnifyPlayButtonAllSurfacesIxp or v2)
		then
			local horizontalPadding = self.props.horizontalPadding or 0
			local verticalPadding = self.props.verticalPadding or 0

			return withLocalization({ buyText = "Feature.ExperienceDetails.PlayButtonText.Buy" })(function(p)
				return Roact.createElement(PlayButton, {
					universeId = self.props.universeId,
					placeId = self.props.placeIdOverride,
					referralSource = self.props.referralSource,
					eventContext = self.props.launchExperienceEventContext,
					launchSource = self.props.launchSource,
					experienceJoinData =
						if self.props.launchDataOverride then { launchData = self.props.launchDataOverride } else nil,

					reportExperienceLaunched = self.reportExperienceLaunched,
					fiatText = p.buyText,
					hideOptionalText = not self.props.showButtonText,
					buttonSize = ButtonSize.Medium,
					isPlayableWhenLoading = true,
					useUIBloxButton = self.props.unifyToUIBloxIxp,
					onPurchaseRequiredCallback = self.props.openGameDetails,
					preferSecondaryPlayButton = true,
					fillBehavior = not self.props.width and "Fill" or nil,
					hasShownCompleteIarcRating =
						if FFlagLuaAppPlayButtonShowedMaturityRating then self.props.hasShownCompleteIarcRating else nil,

					width = self.props.width,
					Position = UDim2.new(0, horizontalPadding, 1, -verticalPadding - v),
				})
			end)
		end
	end

	local appExperienceActionRow = withLocalization({
		unlockText = "Feature.ExperienceDetails.PlayButtonText.Unlock",
		unavailableText = "Feature.ExperienceDetails.PlayButtonText.Unavailable",
		buyText = "Feature.ExperienceDetails.PlayButtonText.Buy",
		playDemoText = "Feature.ExperienceDetails.PlayButtonText.PlayDemo",
		playtestText = FFlagLuaAppPlayButtonPrivatePT and "Feature.ExperienceDetails.PlayButtonText.Playtest" or nil,

		playText = if FFlagLuaAppTextOnlyPlayButton or FFlagLuaAppIconTextPlayButton
			then FFlagLuaAppUpdatePlayButtonText and "Feature.ExperienceDetails.PlayButtonText.Play" or "Feature.ExperienceDetails.PlayButtonText.ActionNeeded"
			else nil,
	})(function(data)
		return Roact.createElement(ExperienceActionRow, {
			isActionable = self:isButtonEnabled(),
			buttonLoading = if FFlagLuaAppSupportDisablePlayableWhenLoading
				then self.props.playButtonState == PlayButtonStates.Loading
				else nil,

			text = self:getButtonText(data),
			icon = self:getButtonIcon(),
			buttonType = self:getButtonType(),
			onPlayPressed = self.onPlayPressed,
			onOverflowPressed = if GetFFlagIsSquadEnabled() and self:isOverflowButtonVisible()
				then self.props.onPlaySquadButtonActivated
				else nil,

			horizontalPadding = self.props.horizontalPadding,
			verticalPadding = self.props.verticalPadding,
			height = self.props.height,
			DO_NOT_USE_useUIBloxButton =
				if getFFlagUIBloxUseFoundationButton() or FFlagLuaAppPlayButtonOptOutFoundationButton then true else nil,
		})
	end)

	if not FFlagDebugEnablePopForcePicker then
		return appExperienceActionRow
	end
	local PopForcePicker = require(parent.GamePlayButton.PopForcePicker)

	return Roact.createElement("Frame", {
		Name = "PopForcePickerWrapper",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
		PlaySlot = Roact.createElement("Frame", {
			LayoutOrder = 1,
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
		}, {
			Flex = Roact.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
			AppExperienceActionRow = appExperienceActionRow,
		}),
		PopForcePickerAnchor = Roact.createElement("Frame", {
			LayoutOrder = 2,
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Picker = Roact.createElement(PopForcePicker, { compact = true }),
		}),
	})
end

function AppExperienceActionRow:isOverflowButtonVisible()
	return GetFFlagIsSquadEnabled()
		and (
			self.props.playButtonState == PlayButtonStates.PlayableWithParty
			or self.props.playButtonState == PlayButtonStates.WaitingForParty
		)
end

function AppExperienceActionRow:isButtonEnabled()
	if
		FFlagLuaAppEnablePlayableStateWhenLoading
		and self.props.playabilityStatus == nil
		and GetFFlagIsSquadEnabled()
		and self.props.playButtonState == PlayButtonStates.WaitingForParty
	then
		return false
	end

	return self.props.playabilityStatus == nil
		or self.props.playButtonState == PlayButtonStates.Playable
		or not FFlagLuaAppSupportDisablePlayableWhenLoading and self.props.playButtonState == PlayButtonStates.Loading
		or GetFFlagIsSquadEnabled() and self.props.playButtonState == PlayButtonStates.PlayableWithParty
		or self:isActionNeeded()
		or self:requiresPurchase()
		or self:requiresFiatPurchase()
		or self.props.playButtonState == PlayButtonStates.DemoMode
		or FFlagLuaAppPlayButtonPrivatePT and self.props.playButtonState == PlayButtonStates.Playtest
end

function AppExperienceActionRow:requiresFiatPurchase(): boolean
	return self.props.playButtonState == PlayButtonStates.FiatPaidAccess
end

function AppExperienceActionRow:requiresPurchase(): boolean
	return self.props.playButtonState == PlayButtonStates.PaidAccess
end

function AppExperienceActionRow:isActionNeeded(): boolean
	return self.props.playButtonState == PlayButtonStates.ActionNeeded
end

function AppExperienceActionRow:getButtonText(data)
	if self.props.showButtonText and not self:isButtonEnabled() then
		if GetFFlagIsSquadEnabled() and self.props.playButtonState == PlayButtonStates.WaitingForParty then
			return nil
		end
		return data.unavailableText
	end

	if self:isActionNeeded() then
		return data.unlockText
	elseif self:requiresPurchase() then
		return tostring(self.props.price or "--")
	elseif self:requiresFiatPurchase() then
		return data.buyText
	elseif self.props.playButtonState == PlayButtonStates.DemoMode then
		return data.playDemoText
	elseif FFlagLuaAppPlayButtonPrivatePT and self.props.playButtonState == PlayButtonStates.Playtest then
		return data.playtestText
	end
	if
		(FFlagLuaAppTextOnlyPlayButton or FFlagLuaAppIconTextPlayButton)
		and self.props.playButtonState == PlayButtonStates.Playable
	then
		return data.playText
	end

	return nil
end

function AppExperienceActionRow:getButtonType()
	if
		FFlagLuaAppSupportDisablePlayableWhenLoading
		and (defineFastFlag or not FFlagLuaAppPlayButtonLoadingPrimary)
		and self.props.playButtonState == PlayButtonStates.Loading
	then
		if defineFastFlag then
			return if FFlagLuaAppPlayButtonLoadingPrimary then ButtonType.PrimaryContextual else ButtonType.Secondary
		end
		return ButtonType.Secondary
	end

	if
		self.props.playButtonState == PlayButtonStates.DemoMode
		or FFlagLuaAppPlayButtonPrivatePT and self.props.playButtonState == PlayButtonStates.Playtest
	then
		return ButtonType.PrimarySystem
	elseif not self:isButtonEnabled() then
		return ButtonType.Secondary
	end
	return ButtonType.PrimaryContextual
end

function AppExperienceActionRow:getButtonIcon()
	if FFlagLuaAppSupportDisablePlayableWhenLoading and self.props.playButtonState == PlayButtonStates.Loading then
		return nil
	elseif self:requiresPurchase() then
		return Images["icons/common/robux"]
	end
	if
		self:requiresFiatPurchase()
		or self.props.playButtonState == PlayButtonStates.DemoMode
		or FFlagLuaAppPlayButtonPrivatePT and self.props.playButtonState == PlayButtonStates.Playtest
		or self:isActionNeeded()
	then
		return nil
	elseif FFlagLuaAppTextOnlyPlayButton and self.props.playButtonState == PlayButtonStates.Playable then
		return nil
	elseif not self:isButtonEnabled() then
		if GetFFlagIsSquadEnabled() and self.props.playButtonState == PlayButtonStates.WaitingForParty then
			return Images["icons/common/play"]
		end
		return Images["icons/status/unavailable"]
	end

	return Images["icons/common/play"]
end

local function fn(props)
	local roactService = useRoactService(RoactNetworking)

	local playButtonState = usePlayButtonState(
		roactService,
		props.universeId,
		props.fetchDelayInSeconds,
		if FFlagLuaAppEnablePlayableStateWhenLoading then true else nil,
		if FFlagLuaAppPlayButtonLoadingDurationTelemetry then true else nil,
		if FFlagLuaAppPlayButtonLoadingDurationTelemetry then props.launchExperienceEventContext else nil
	)

	local v
	if props.launchDataOverride then
		v = { launchData = props.launchDataOverride }
	end

	local onPlayButtonActivated = useOnPlayButtonCallback(
		props.universeId,
		props.referralSource,
		props.launchExperienceEventContext or "PlayButton",
		nil,
		props.launchSource or "UnknownLaunchSource",
		v,
		props.placeIdOverride,
		nil,
		if FFlagLuaAppPlayButtonShowedMaturityRating then props.hasShownCompleteIarcRating else nil
	)

	local onPlaySquadButtonActivated
	if GetFFlagIsSquadEnabled() then
		onPlaySquadButtonActivated = useOnPlaySquadButtonCallback(
			MenuDirection.Up,
			playButtonState.playButtonState,
			props.referralSource,
			props.universeId
		)
	end

	local userExperiment, v2
	if FFlagLuaAppUnifyPlayButtonAllSurfacesIxp then
		userExperiment, v2 = useUserExperiment(
			{ AppUserLayers.PlayButtonUXExposureLayer },
			function(dict)
				local v = dict[AppUserLayers.PlayButtonUXExposureLayer] or {}
				return v.HasUnifiedPlayButton, v.UnifyToUIBlox
			end,
			true
		)
	end

	if FFlagLuaAppLogExposurePlayButtonUX then
		React.useEffect(function()
			IXPService:LogUserLayerExposure(AppUserLayers.PlayButtonUXExposureLayer)
		end, {})
	end

	local v3
	if FFlagLuaAppSupportDisablePlayableWhenLoading then
		local appPolicy = useAppPolicy(function(p)
			return p.getDisablePlayableWhenLoading()
		end)

		v3 = FFlagLuaAppDisablePlayableWhenLoadingForce or appPolicy
	end

	local playButtonState2
	if FFlagLuaAppEnablePlayableStateWhenLoading or FFlagLuaAppSupportDisablePlayableWhenLoading and v3 then
		playButtonState2 = playButtonState.playButtonState
	else
		playButtonState2 = modifyPlayButtonState(playButtonState.playButtonState) -- inferred equivalent call
	end
	if playButtonState.secondaryPlayButtonState ~= nil then
		playButtonState2 = playButtonState.secondaryPlayButtonState
	end

	local joined = Cryo.Dictionary.join(props, {
		playabilityStatus = playButtonState.playabilityStatus,
		onPlayButtonActivated = onPlayButtonActivated,
		onPlaySquadButtonActivated = onPlaySquadButtonActivated,
		playButtonState = playButtonState2,
		hasUnifiedPlayButtonIxp = if FFlagLuaAppUnifyPlayButtonAllSurfacesIxp then userExperiment else nil,
		unifyToUIBloxIxp = if FFlagLuaAppUnifyPlayButtonAllSurfacesIxp then v2 else nil,
	})

	return Roact.createElement(AppExperienceActionRow, joined)
end

fn = RoactRodux.connect(function(p, p2)
	local universeId = p2.universeId

	local v = if p[GamesProductInfoReducer.key] then p[GamesProductInfoReducer.key][universeId] else nil

	return {
		price = if v ~= nil then v.price else nil,
		centralOverlayType = if GetFFlagIsSquadEnabled() then p.CentralOverlay.OverlayType else nil,
	}
end, function(callback)
	return {
		closeCentralOverlay = function()
			return callback(closeCentralOverlay())
		end,
	}
end)(fn)

fn = RoactServices.connect({ sessionService = AppSessionService })(fn)

return fn