local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local Otter = require(CorePackages.Packages.Otter)
local Cryo = require(CorePackages.Packages.Cryo)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)
local Display = require(CorePackages.Workspace.Packages.Display)

local StatsUtils = require(RobloxGui.Modules.Stats.StatsUtils)

local parent = script.Parent
local presentationCommon = parent.Parent.PresentationCommon
local parent2 = parent.Parent.Parent

local useLeaderboardStore = PlayerList.Hooks.useLeaderboardStore
local usePlatformLeaderboard = PlayerList.Hooks.usePlatformLeaderboard
local Constants = PlayerList.Common.Constants

local PlayerEntryContainer = require(parent2.Components.Container.PlayerEntryContainer)
local PlayerListDisplayContainer = require(parent2.Components.Container.PlayerListDisplayContainer)
local TenFootSideBar = require(presentationCommon.TenFootSideBar)

local connection = parent2.Components.Connection
local EventConnections = require(connection.EventConnections)
local ContextActionsBinder = require(connection.ContextActionsBinder)
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues

local FFlagPlayerListFixPlatformLeaderboardSizing = PlayerList.Flags.FFlagPlayerListFixPlatformLeaderboardSizing
local FFlagPlayerListTwoTabsOnLegacy = PlayerList.Flags.FFlagPlayerListTwoTabsOnLegacy

local options = {
	dampingRatio = 1,
	frequency = 7,
}

local signal = if FFlagPlayerListFixPlatformLeaderboardSizing and FFlagPlayerListTwoTabsOnLegacy
	then Signals.createSignal(false)
	else nil

local PlayerListApp = Roact.PureComponent:extend("PlayerListApp")

local function shouldShowNeutralTeam(players): boolean -- 1 equivalent call inferred from this helper
	for _, player in ipairs(players) do
		if player.Team == nil then
			return true
		end
	end
	return false
end

local function getTeamCount(teams, players)
	local set = {}
	local count = 0
	for _, team in pairs(teams) do
		if not set[team.TeamColor.Number] then
			set[team.TeamColor.Number] = true
			count += 1
		end
	end
	if count > 0 and shouldShowNeutralTeam(players) then -- inferred equivalent call
		count += 1
	end
	return count
end

function PlayerListApp:init()
	self.state = { visible = true }

	self.positionOffset, self.updatePositionOffset = Roact.createBinding(UDim2.new(0, 0, 0, 0))

	self.positionMotor = Otter.createSingleMotor(0)
	self.positionMotor:onStep(function(xScale)
		self.updatePositionOffset(UDim2.new(xScale, 0, 0, 0))
	end)
	self.positionMotor:onComplete(function(_)
		if not self.props.displayOptions.isVisible then
			self:setState({ visible = false })
		end
	end)
	self.disposeUiScaleEffect = Signals.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)
end

function PlayerListApp:render()
	if not self.state.visible then
		return Roact.createFragment({
			Roact.createElement(ContextActionsBinder),

			Roact.createElement(EventConnections),
		})
	end
	return WithLayoutValues(function(props)
		local containerPosition = props.ContainerPosition
		local containerSize = props.ContainerSize
		local anchorPoint = props.AnchorPoint
		if not props.IsTenFoot and self.props.displayOptions.performanceStatsVisible then
			containerPosition += UDim2.fromOffset(0, StatsUtils.ButtonHeight)
		end

		containerPosition += UDim2.fromOffset(0, props.TopBarOffset * self.state.UiScale)

		local v = props.MaxLeaderstats
		if self.props.displayOptions.isSmallTouchDevice then
			v = props.MaxLeaderstatsSmallScreen
		end

		local min = math.min(self.props.gameStatsCount, v)

		if min > 0 then
			local sum = props.StatEntrySizeX + props.EntryPadding
			containerSize += UDim2.new(0, sum * min, 0, 0)
		end

		local xOffset

		if props.IsTenFoot then
			xOffset = props.EntrySizeX
		else
			local entryBaseSizeX = props.EntryBaseSizeX
			xOffset = entryBaseSizeX + math.min(4, min) * props.EntrySizeIncreasePerStat

			containerSize += UDim2.new(0, props.ExtraContainerPadding, 0, 0)

			if FFlagPlayerListFixPlatformLeaderboardSizing and self.props.hasPlatformLeaderboard then
				xOffset = math.max(xOffset, Constants.PLATFORM_PANEL_WIDTH - containerSize.X.Offset)
			end

			local sum = props.PlayerDropDownSizeX + props.PlayerDropDownOffset
			local sum2 = containerSize.X.Offset + props.ContainerPadding * 2 + sum

			if xOffset > self.props.screenSizeX - sum2 then
				xOffset = self.props.screenSizeX - sum2
			end
			containerSize += UDim2.new(0, xOffset, 0, 0)
		end

		local y = math.huge
		local flag = Players.MaxPlayers >= 6 and Players.MaxPlayers <= 12
		if flag then
			local v2 = Players.MaxPlayers * 26
			local teamCount = getTeamCount(self.props.teams, self.props.players)
			y = v2 + teamCount * 20
		end
		local vector2 = Vector2.zero
		if FFlagPlayerListFixPlatformLeaderboardSizing and self.props.hasPlatformLeaderboard then
			vector2 = Vector2.new(
				math.min(Constants.PLATFORM_PANEL_WIDTH, containerSize.X.Offset),
				Constants.LEGACY_PLATFORM_PANEL_MIN_HEIGHT
			)
			y = math.max(y, vector2.Y)
		end

		local children = ({})

		if props.IsTenFoot then
			for _, player in ipairs(self.props.players) do
				if player == Players.LocalPlayer then
					children.TitlePlayerEntry = Roact.createElement("Frame", {
						Position = UDim2.fromOffset(0, 0),
						Size = UDim2.new(1, props.EntryXOffset, 0, props.PlayerEntrySizeY),
						BackgroundTransparency = 1,
					}, {
						PlayerEntry = Roact.createElement(PlayerEntryContainer, {
							entrySizeX = xOffset,
							titlePlayerEntry = true,
							player = player,
							playerIconInfo = self.props.playerIconInfo[player.UserId],
							playerRelationship = self.props.playerRelationship[player.UserId],
						}),
					})
					break
				end
			end
		end

		children.PlayerScrollList = Roact.createElement(PlayerListDisplayContainer, {
			screenSizeY = self.props.screenSizeY,
			entrySize = xOffset,
			isVisible = self.state.visible,
		})
		children.EventConnections = Roact.createElement(EventConnections)
		children.ContextActionsBindings = Roact.createElement(ContextActionsBinder)

		if self.props.displayOptions.isTenFootInterface then
			children.TenFootSideBar = Roact.createElement(TenFootSideBar)
		end

		return Roact.createElement("Frame", {
			Position = containerPosition,
			AnchorPoint = anchorPoint,
			Size = containerSize,
			BackgroundTransparency = 1,
			Visible = self.state.visible,
			ZIndex = if props.IsTenFoot then 2 else 1,
			AutoLocalize = false,

			[Roact.Ref] = self.rootRef,
		}, {
			OffsetFrame = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = self.positionOffset,
				BackgroundTransparency = 1,
			}, children),

			UISizeConstraint = Roact.createElement("UISizeConstraint", {
				MinSize = vector2,
				MaxSize = Vector2.new(math.huge, y),
			}) or nil,
		})
	end)
end

function PlayerListApp:didMount()
	self:setState({ visible = self.props.displayOptions.isVisible })
end

function PlayerListApp:didUpdate(p, _)
	if self.props.displayOptions.isVisible ~= p.displayOptions.isVisible then
		if self.props.displayOptions.isTenFootInterface then
			self:setState({ visible = self.props.displayOptions.isVisible })
		elseif self.props.displayOptions.isVisible then
			self:setState({ visible = true })
			self.positionMotor:setGoal(Otter.instant(0.2))
			self.positionMotor:step(0)
			self.positionMotor:setGoal(Otter.spring(0, options))
		else
			self.positionMotor:setGoal(Otter.spring(1.1, options))
		end
	end
end

function PlayerListApp:willUnmount()
	self.positionMotor:destroy()
	self.positionMotor = nil

	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end
end

local function mapStateToProps(data)
	return {
		screenSizeX = data.screenSize.X,
		screenSizeY = data.screenSize.Y,

		displayOptions = data.displayOptions,
		players = data.players,
		playerStats = data.playerStats,
		playerIconInfo = data.playerIconInfo,
		playerRelationship = data.playerRelationship,
		gameStats = data.gameStats,

		teams = data.teams,
	}
end

local function PlayerListAppWithLeaderboardStore(props)
	local leaderboardStore = useLeaderboardStore()

	local computed = Signals.createComputed(function(p)
		return if leaderboardStore then leaderboardStore.getGameStatsList().getCount(p) else #props.gameStats
	end)
	local gameStatsCount = SignalsReact.useSignalState(computed)

	local hasPlatformLeaderboard = false
	if FFlagPlayerListFixPlatformLeaderboardSizing and FFlagPlayerListTwoTabsOnLegacy then
		local platformLeaderboard = usePlatformLeaderboard()

		local v = if platformLeaderboard then platformLeaderboard.getHasActiveLeaderboard else signal

		hasPlatformLeaderboard = SignalsReact.useSignalState(v)
	end

	return Roact.createElement(
		PlayerListApp,
		Cryo.Dictionary.join(props, {
			gameStatsCount = gameStatsCount,
			hasPlatformLeaderboard = hasPlatformLeaderboard,
		})
	)
end

return RoactRodux.connect(mapStateToProps, nil)(PlayerListAppWithLeaderboardStore)