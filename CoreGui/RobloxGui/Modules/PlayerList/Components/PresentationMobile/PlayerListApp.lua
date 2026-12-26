local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Otter = require(CorePackages.Packages.Otter)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts

local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local useLayoutValues = PlayerList.Common.useLayoutValues
local Constants = PlayerList.Common.Constants

local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local TopBarConstants = require(Modules.TopBar.Constants)
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()

local Foundation = require(CorePackages.Packages.Foundation)
local useTokens = Foundation.Hooks.useTokens

local parent = script.Parent
local parent2 = parent.Parent.Parent

local SetPlayerListVisibility = require(parent2.Actions.SetPlayerListVisibility)
local SetIsUsingGamepad = require(parent2.Actions.SetIsUsingGamepad)

local PlayerListDisplayContainer = require(parent2.Components.Container.PlayerListDisplayContainer)
local PlayerDropDown = require(parent.PlayerDropDown)

local connection = parent2.Components.Connection
local EventConnections = require(connection.EventConnections)
local ContextActionsBinder = require(connection.ContextActionsBinder)
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues

local FFlagPlayerListFixMobileScrolling = require(parent2.Flags.FFlagPlayerListFixMobileScrolling)

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local function map(p, p2, p3, p4, p5) -- 2 equivalent calls inferred from this helper
	return (p - p2) * (p5 - p4) / (p3 - p2) + p4
end

local PlayerListApp = Roact.PureComponent:extend("PlayerListApp")

local function playerListSizeFromViewportSize(
	object,
	vector,
	playerListSizeMin: number?,
	playerListSizeMax: number?
): UDim2
	local min = math.min(vector.x, vector.y)
	local max = math.max(vector.x, vector.y)
	local value = map(min, 320, 375, 270, 330) -- inferred equivalent call
	local value2 = map(max, 480, 670, 434, 480) -- inferred equivalent call
	local v
	if value > 500 then
		v = playerListSizeMin
	else
		v = math.clamp(value, math.min(270, min - 24), 500)
	end

	local v2
	if value2 > 600 then
		v2 = playerListSizeMax
	else
		v2 = math.clamp(value2, math.min(434, max - 24), 600)
	end

	local xOffset = vector.x > vector.y and v2 or v
	local yOffset = vector.y > vector.x and v2 or v

	if enabled and vector.y < vector.x then
		yOffset -= TopBarConstants.TopBarHeight * object.state.UiScale - 24
	end

	return UDim2.fromOffset(xOffset, yOffset)
end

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
	self.state = { visible = false }

	self.disposeUiScaleEffect = Signals.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)

	self.bodyTransparency, self.updateBodyTransparency = Roact.createBinding(0.5)
	self.bodyTransparencyMotor = Otter.createSingleMotor(1)
	self.bodyTransparencyMotor:onStep(function(p)
		self.updateBodyTransparency(p)
		self.props.setLayerCollectorEnabled(p < 0.99 or self.props.displayOptions.isVisible)
	end)
	self.bodyTransparencyMotor:onComplete(function()
		if not self.props.displayOptions.isVisible then
			self:setState({ visible = false })
		end
	end)

	self.bgTransparency, self.updateBgTransparency = Roact.createBinding(0)
	self.bgTransparencyMotor = Otter.createSingleMotor(1)
	self.bgTransparencyMotor:onStep(self.updateBgTransparency)

	self.frameScale, self.updateFrameScale = Roact.createBinding(1)
	self.frameScaleMotor = Otter.createSingleMotor(0)
	self.frameScaleMotor:onStep(function(p)
		self.updateFrameScale(p)
	end)

	self.titleRef = Roact.createRef()
	self.closeRef = Roact.createRef()
end

function PlayerListApp:renderBodyChildren(_, children)
	local visible = self.state.visible
	local isDropDownVisible = self.props.isDropDownVisible

	local size_1100 = self.props.tokens.Size.Size_1100
	local size_500 = self.props.tokens.Size.Size_500

	return {
		UIScale = Roact.createElement("UIScale", { Scale = self.frameScale }),

		UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),

		TitleText = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, size_1100),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			Font = AppFonts.default:getBold(),
			Visible = visible and not isDropDownVisible,
			TextSize = self.props.tokens.FontSize.FontSize_500,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Text = RobloxTranslator:FormatByKey("InGame.PlayerList.Leaderboard"),
			[Roact.Ref] = self.titleRef,
		}),

		CloseButton = Roact.createElement("ImageButton", {
			Image = "rbxasset://textures/ui/InspectMenu/x.png",
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(size_500, size_500),
			Position = UDim2.fromOffset(size_500 / 2, size_500),
			BackgroundTransparency = 1,
			Visible = visible and not isDropDownVisible,
			ZIndex = 0,

			[Roact.Ref] = self.closeRef,
			[Roact.Event.Activated] = function()
				self.props.setPlayerListVisible(false)
			end,
		}),

		ContentFrame = Roact.createElement("Frame", {
			Position = UDim2.new(0.5, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.new(1, 0, 1, -size_1100),
			BackgroundTransparency = 1,
			Visible = visible and not isDropDownVisible,
			AutoLocalize = false,
		}, children),
	}
end

function PlayerListApp:render()
	if not self.state.visible then
		return Roact.createElement(ContextActionsBinder)
	end
	return WithLayoutValues(function()
		local layoutValues = self.props.layoutValues

		local entrySize

		if layoutValues.IsTenFoot then
			entrySize = layoutValues.EntrySizeX
		else
			entrySize = layoutValues.EntryBaseSizeX + 4 * layoutValues.EntrySizeIncreasePerStat

			local sum = layoutValues.PlayerDropDownSizeXMobile + layoutValues.PlayerDropDownOffset
			local sum2 = layoutValues.ContainerPadding * 2 + sum

			if entrySize > self.props.screenSizeX - sum2 then
				entrySize = self.props.screenSizeX - sum2
			end
		end

		local v = math.huge
		local flag = Players.MaxPlayers >= 6 and Players.MaxPlayers <= 12
		if flag then
			local v2 = Players.MaxPlayers * 26
			local teamCount = getTeamCount(self.props.teams, self.props.players)
			v = v2 + teamCount * 20
		end
		local offset = TopBarConstants.TopBarHeight * self.state.UiScale

		local children = ({})

		if self.state.visible then
			children.PlayerScrollList = Roact.createElement(PlayerListDisplayContainer, {
				screenSizeY = self.props.screenSizeY,
				entrySize = entrySize,
				isVisible = self.props.displayOptions.isVisible,
			})
		end
		children.EventConnections = Roact.createElement(EventConnections)
		children.ContextActionsBindings = Roact.createElement(ContextActionsBinder)

		return Roact.createElement("ImageButton", {
			Active = self.props.displayOptions.isVisible,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundColor3 = Color3.fromRGB(17, 18, 20),
			BackgroundTransparency = self.bgTransparency,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			AutoLocalize = false,
			AutoButtonColor = false,
			Selectable = not FFlagPlayerListFixMobileScrolling,
			Image = "",
			[Roact.Event.Activated] = function()
				self.props.setPlayerListVisible(false)
			end,
		}, {
			PlayerDropDown = Roact.createElement(PlayerDropDown, {
				contentsVisible = true,
				selectedPlayer = self.props.dropDownPlayer,
			}),

			BodyPadding = if enabled and self.props.screenSizeY < self.props.screenSizeX
				then Roact.createElement("UIPadding", { PaddingTop = UDim.new(0, offset) })
				else nil,

			BodyBackground = Roact.createElement("Frame", {
				Size = playerListSizeFromViewportSize(
					self,
					Vector2.new(self.props.screenSizeX, self.props.screenSizeY),
					layoutValues.PlayerListSizeMin,
					layoutValues.PlayerListSizeMax
				),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundColor3 = Color3.fromRGB(17, 18, 20),
				BackgroundTransparency = self.bodyTransparency,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
			}, self:renderBodyChildren(v, children)),
		})
	end)
end

function PlayerListApp:didMount()
	self.props.setLayerCollectorEnabled(false)
	self:setState({ visible = self.props.displayOptions.isVisible })
end

function PlayerListApp:willUnmount()
	self.props.setLayerCollectorEnabled(true)
	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end
end

function PlayerListApp:didUpdate(p, _)
	local isVisible = self.props.displayOptions.isVisible
	local isDropDownVisible = self.props.isDropDownVisible

	if isVisible ~= p.displayOptions.isVisible then
		GuiService:SetMenuIsOpen(isVisible, Constants.PLAYER_LIST_MENU)
	end

	if isVisible then
		self:setState({ visible = true })
	end

	if isVisible ~= p.displayOptions.isVisible and isVisible then
		local result = UserInputService:GetLastInputType().Name:find("Gamepad")
		self.props.setIsUsingGamepad(result ~= nil)
	end

	local v = if isDropDownVisible or isVisible then 0.7 else 1
	self.bgTransparencyMotor:setGoal(Otter.spring(v, options))

	local v2 = isDropDownVisible and isVisible

	local v3 = 1.25
	if v2 then
		v3 = 0.95
	elseif isVisible then
		v3 = 1
	end

	self.frameScaleMotor:setGoal(Otter.spring(v3, options))

	local v4 = 1
	if v2 then
		v4 = 0.8 * self.props.preferredTransparency
	elseif isVisible then
		v4 = 0.2 * self.props.preferredTransparency
	end

	self.bodyTransparencyMotor:setGoal(Otter.spring(v4, options))
end

local function mapStateToProps(data)
	return {
		isDropDownVisible = data.playerDropDown.isVisible,

		screenSizeX = data.screenSize.X,
		screenSizeY = data.screenSize.Y,

		preferredTransparency = data.settings.preferredTransparency,

		displayOptions = data.displayOptions,
		players = data.players,
		playerStats = data.playerStats,
		playerIconInfo = data.playerIconInfo,
		playerRelationship = data.playerRelationship,
		gameStats = data.gameStats,

		teams = data.teams,
	}
end

local function mapDispatchToProps(callback)
	return {
		setPlayerListVisible = function(playerListVisible)
			return callback(SetPlayerListVisibility(playerListVisible))
		end,
		setIsUsingGamepad = function(isUsingGamepad)
			return callback(SetIsUsingGamepad(isUsingGamepad))
		end,
	}
end

local function fn(p)
	local layoutValues = useLayoutValues()
	local tokens = useTokens()

	return Roact.createElement(PlayerListApp, Cryo.Dictionary.join(p, {
		layoutValues = layoutValues,
		tokens = tokens,
	}))
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(fn)