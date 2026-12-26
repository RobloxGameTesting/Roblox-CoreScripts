local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local Cryo = require(parent.Cryo)
local t = require(parent.t)
local GameProductInfoRodux = require(parent.GameProductInfoRodux)
local GamesProductInfoReducer = GameProductInfoRodux.GamesProductInfoReducer
local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local PlayButtonStates = require(script.Parent.PlayButtonStates)
local useOnPlayButtonCallback = require(script.Parent.useOnPlayButtonCallback)
local useOnPlaySquadButtonCallback = require(script.Parent.useOnPlaySquadButtonCallback)
local usePlayButtonState = require(script.Parent.usePlayButtonState)
local PlayButtonView = require(script.Parent.PlayButtonView)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local menuDirection = require(parent.UIBlox).App.Menu.MenuDirection

local LegacyPlayButton = require(script.Parent.LegacyPlayButton)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local FFlagLuaAppPlayButtonLoadingDurationTelemetry = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingDurationTelemetry

local FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP = require(parent.SharedFlags).FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP

local FIntLuaAppPlayButtonSecondaryButtonGap = require(parent.SharedFlags).FIntLuaAppPlayButtonSecondaryButtonGap
local FFlagLuaAppPlayButtonPrivatePT = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePT

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

local function fn(props)
	local localized = useLocalization({
		join = "Feature.ExperienceDetails.PlayButtonText.ActionNeeded",
		play = "Feature.ExperienceDetails.PlayButtonText.Play",
		playDemo = "Feature.ExperienceDetails.PlayButtonText.PlayDemo",
		playtest = FFlagLuaAppPlayButtonPrivatePT and "Feature.ExperienceDetails.PlayButtonText.Playtest" or nil,
		unlock = "Feature.ExperienceDetails.PlayButtonText.Unlock",
		joinWithParty = "Feature.Squads.Action.JoinWithParty",
		unavailable = "Feature.ExperienceDetails.PlayButtonText.Unavailable",
		waitingForParty = "Feature.Squads.Action.WaitingForParty",
	})
	local tokens = useTokens()

	return Roact.createElement("Frame", {
		Size = props.Size,
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		PlayButtonView = Roact.createElement(PlayButtonView, {
			playButtonState = props.playButtonState,
			gameProductInfo = props.gameProductInfo,
			localized = localized,
			tokens = tokens,
			onPlayButtonActivated = props.onPlayButtonActivated,
			onPlaySquadButtonActivated = props.onPlaySquadButtonActivated or function() end,
			shouldLaunchWhenLoading = false,
			shouldLaunchOnReleaseAfterUnmount = false,
			squadButtonMenuDirection = menuDirection.Up,
			buttonSize = InputSize.Large,
			width = UDim.new(1, 0),
			useUIBloxButton = true,
			testId = props.testId,
		}),
	})
end

local PlayButtonContainer = Roact.PureComponent:extend("PlayButtonContainer")

PlayButtonContainer.validateProps = t.strictInterface({
	universeId = t.string,
	Size = t.optional(t.UDim2),
	LayoutOrder = t.optional(t.number),
	referralSource = t.optional(t.string),
	experienceJoinData = t.optional(t.table),
	placeId = t.optional(t.string),
	testId = t.optional(t.string),
	shouldUseUnifiedPlayButtonView =
		if FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP then t.optional(t.boolean) else nil,

	hasShownCompleteIarcRating = if FFlagLuaAppPlayButtonShowedMaturityRating then t.optional(t.boolean) else nil,

	onPlayButtonCallback = t.callback,
	onPlaySquadButtonCallback = if GetFFlagIsSquadEnabled() then t.callback else nil,
	playButtonState = t.string,
	secondaryPlayButtonState = t.optional(t.string),

	gameProductInfo = t.optional(t.table),
})

function PlayButtonContainer:init()
	self.isMounted = false

	function self.onPlayButtonActivated()
		if not self.isMounted then
			return
		end

		self.props.onPlayButtonCallback(self.props.playButtonState)
	end

	function self.onSecondaryPlayButtonActivated()
		if not self.isMounted then
			return
		end

		self.props.onPlayButtonCallback(self.props.secondaryPlayButtonState)
	end

	if GetFFlagIsSquadEnabled() then
		self.onPlaySquadButtonActivated = function(p)
			if not self.isMounted then
				return
			end

			self.props.onPlaySquadButtonCallback(p)
		end
	else
		self.onPlaySquadButtonActivated = nil
	end
end

function PlayButtonContainer:didMount()
	self.isMounted = true
end

function PlayButtonContainer:willUnmount()
	self.isMounted = false
end

function PlayButtonContainer:render()
	local size = self.props.Size
	local layoutOrder = self.props.LayoutOrder
	local playButtonState = self.props.playButtonState
	local gameProductInfo = self.props.gameProductInfo
	local price = gameProductInfo and gameProductInfo.price or 0

	if FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP and self.props.shouldUseUnifiedPlayButtonView then
		if self.props.secondaryPlayButtonState ~= nil then
			local udim = UDim2.new(0.5, -FIntLuaAppPlayButtonSecondaryButtonGap / 2, 1, 0)

			return Roact.createElement("Frame", {
				Size = size,
				LayoutOrder = layoutOrder,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, FIntLuaAppPlayButtonSecondaryButtonGap),
				}),
				PlayButton = Roact.createElement(fn, {
					Size = udim,
					LayoutOrder = 1,
					playButtonState = playButtonState,
					gameProductInfo = gameProductInfo,
					onPlayButtonActivated = self.onPlayButtonActivated,
					onPlaySquadButtonActivated = self.onPlaySquadButtonActivated,
					testId = self.props.testId,
				}),
				SecondaryPlayButton = Roact.createElement(fn, {
					Size = udim,
					LayoutOrder = 2,
					playButtonState = self.props.secondaryPlayButtonState,
					gameProductInfo = gameProductInfo,
					onPlayButtonActivated = self.onSecondaryPlayButtonActivated,
					onPlaySquadButtonActivated = self.onPlaySquadButtonActivated,
					testId = if self.props.testId then self.props.testId .. "--secondary" else nil,
				}),
			})
		end

		return Roact.createElement(fn, {
			Size = size,
			LayoutOrder = layoutOrder,
			playButtonState = playButtonState,
			gameProductInfo = gameProductInfo,
			onPlayButtonActivated = self.onPlayButtonActivated,
			onPlaySquadButtonActivated = self.onPlaySquadButtonActivated,
			testId = self.props.testId,
		})
	end

	if self.props.secondaryPlayButtonState ~= nil then
		local udim = UDim2.new(0.5, -FIntLuaAppPlayButtonSecondaryButtonGap / 2, 1, 0)

		return Roact.createElement("Frame", {
			Size = size,
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, FIntLuaAppPlayButtonSecondaryButtonGap),
			}),
			PlayButton = Roact.createElement(LegacyPlayButton, {
				Size = udim,
				LayoutOrder = 1,
				playButtonState = playButtonState,
				price = price,
				localizedFiatPrice = gameProductInfo and gameProductInfo.localizedFiatPrice or "",
				onPlayButtonActivated = self.onPlayButtonActivated,
				onPlaySquadButtonActivated = if GetFFlagIsSquadEnabled() then self.onPlaySquadButtonActivated else nil,
				testId = self.props.testId,
			}),
			SecondaryPlayButton = Roact.createElement(LegacyPlayButton, {
				Size = udim,
				LayoutOrder = 2,
				playButtonState = self.props.secondaryPlayButtonState,
				price = price,
				localizedFiatPrice = gameProductInfo and gameProductInfo.localizedFiatPrice or "",
				onPlayButtonActivated = self.onSecondaryPlayButtonActivated,
				onPlaySquadButtonActivated = if GetFFlagIsSquadEnabled() then self.onPlaySquadButtonActivated else nil,
				testId = if self.props.testId then self.props.testId .. "--secondary" else nil,
			}),
		})
	end

	return Roact.createElement(LegacyPlayButton, {
		Size = size,
		LayoutOrder = layoutOrder,
		playButtonState = playButtonState,
		price = price,
		localizedFiatPrice = gameProductInfo and gameProductInfo.localizedFiatPrice or "",
		onPlayButtonActivated = self.onPlayButtonActivated,
		onPlaySquadButtonActivated = if GetFFlagIsSquadEnabled() then self.onPlaySquadButtonActivated else nil,
		testId = self.props.testId,
	})
end

local function fn2(props)
	local roactService = useRoactService(RoactNetworking)
	local playButtonState = usePlayButtonState(
		roactService,
		props.universeId,
		nil,
		nil,
		if FFlagLuaAppPlayButtonLoadingDurationTelemetry then true else nil,
		FFlagLuaAppPlayButtonLoadingDurationTelemetry and "PlayButton" or nil
	)

	local onPlayButtonCallback = useOnPlayButtonCallback(
		props.universeId,
		props.referralSource,
		"PlayButton",
		nil,
		"LuaGameCard",
		props.experienceJoinData,
		props.placeId,
		nil,
		if FFlagLuaAppPlayButtonShowedMaturityRating then props.hasShownCompleteIarcRating else nil
	)

	local onPlaySquadButtonCallback
	if GetFFlagIsSquadEnabled() then
		onPlaySquadButtonCallback = useOnPlaySquadButtonCallback(
			menuDirection.Up,
			playButtonState.playButtonState,
			props.referralSource,
			props.universeId
		)
	end

	local playButtonState2 = playButtonState.playButtonState
	local secondaryPlayButtonState = playButtonState.secondaryPlayButtonState
	if secondaryPlayButtonState ~= nil then
		local isUnplayableOther = playButtonState2 == PlayButtonStates.UnplayableOther
		local isUnplayableOther2 = secondaryPlayButtonState == PlayButtonStates.UnplayableOther

		if isUnplayableOther and not isUnplayableOther2 then
			playButtonState2 = secondaryPlayButtonState
			secondaryPlayButtonState = nil
		elseif isUnplayableOther2 then
			secondaryPlayButtonState = nil
		end
	end

	local joined = Cryo.Dictionary.join(props, {
		onPlayButtonCallback = onPlayButtonCallback,
		onPlaySquadButtonCallback = onPlaySquadButtonCallback,
		playButtonState = playButtonState2,
		secondaryPlayButtonState = secondaryPlayButtonState,
	})

	return Roact.createElement(PlayButtonContainer, joined)
end

fn2 = RoactRodux.connect(function(dict, p)
	local universeId = p.universeId
	return { gameProductInfo = dict[GamesProductInfoReducer.key][universeId] }
end)(fn2)

return fn2