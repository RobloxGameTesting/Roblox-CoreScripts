local CorePackages = game:GetService("CorePackages")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local gameOptions = settings():FindFirstChild("Game Options")
local UserInputService = game:GetService("UserInputService")
local PlatformService
pcall(function() PlatformService = game:GetService("PlatformService") end)
local Modules = game:GetService("CoreGui").RobloxGui.Modules

local React = require(CorePackages.Packages.React)
local Utility = require(Modules.Shell.Utility)

local ContextActionEvent = require(Modules.Shell.Components.ContextActionEvent)
local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection
local RenderStep = require(Modules.Shell.Components.RenderStep)

local migrateOverscanToGameBasicSettings = game:GetEngineFeature("MigrateOverscanToGameBasicSettings")

local vector2 = Vector2.new(0.85, 0.85)
local vector2_2 = Vector2.new(0.9, 0.9)

local vector2_3 = Vector2.new(1920, 1080)
local vector2_4 = Vector2.new(0, 0)

local function EdgeImage(props)
	return React.createElement("ImageLabel", {
		Size = UDim2.new(0, 95, 0, 95),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		Rotation = props.Rotation,
		Image = "rbxasset://textures/ui/Shell/ScreenAdjustment/ScreenAdjustmentArrow.png",
	})
end

local Edges = React.Component:extend("Edges")

function Edges:init()
	local function getCurrentEdgePercent(value) -- 4 equivalent calls inferred from this helper
		return Utility.ClampVector2(vector2, Vector2.new(1, 1), value)
	end

	local function getCurrentEdgeSize(edgePercent) -- 4 equivalent calls inferred from this helper
		local vector = edgePercent * vector2_3
		local v = Vector2.new(Utility.Round(vector.X / 2), Utility.Round(vector.Y / 2)) * 2
		return Utility.ClampVector2(vector2_4, vector2_3, v)
	end

	function self.onAdjustThumbstick(_, _, p)
		self._stickPosition = Utility.GamepadLinearToCurve(Vector2.new(p.Position.X, -p.Position.Y), 0.2)
	end

	function self.onAccept()
		pcall(function()
			if migrateOverscanToGameBasicSettings then
				UserGameSettings.Overscan = Vector2.new(
					math.min(1, self._edgePercent.X),
					math.min(1, self._edgePercent.Y)
				)
			else
				gameOptions.OverscanPX = math.min(1, self._edgePercent.X)
				gameOptions.OverscanPY = math.min(1, self._edgePercent.Y)
			end
		end)
		if self.props.onSetEdges then
			self.props.onSetEdges()
		end
	end

	function self.onRenderStep()
		local now = tick()
		if self._lastUpdate then
			if self._stickPosition ~= vector2_4 then
				local elapsed = now - self._lastUpdate
				local v = self._stickPosition * self._acceleration * elapsed * 0.05
				self._edgePercent = getCurrentEdgePercent(v + self._edgePercent) -- inferred equivalent call
				self._acceleration = math.min(self._acceleration + elapsed * 1, 3)

				self:setState({
					currentSize = getCurrentEdgeSize(self._edgePercent), -- inferred equivalent call
				})
			else
				self._acceleration = 1
			end
		end
		self._lastUpdate = now
	end

	function self.onSuspended()
		pcall(function()
			if migrateOverscanToGameBasicSettings then
				UserGameSettings.Overscan = Vector2.new(self._lastSavedOverscan.X, self._lastSavedOverscan.Y)
			else
				gameOptions.OverscanPX = self._lastSavedOverscan.X
				gameOptions.OverscanPY = self._lastSavedOverscan.Y
			end
		end)
	end

	local edgePercent = getCurrentEdgePercent(vector2_2) -- inferred equivalent call
	local currentEdgeSize = getCurrentEdgeSize(edgePercent) -- inferred equivalent call
	if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
		pcall(function()
			if migrateOverscanToGameBasicSettings then
				if UserGameSettings.Overscan.x > 0 and UserGameSettings.Overscan.y > 0 then
					edgePercent = Vector2.new(UserGameSettings.Overscan.x, UserGameSettings.Overscan.y)
					edgePercent = getCurrentEdgePercent(edgePercent) -- inferred equivalent call
					currentEdgeSize = getCurrentEdgeSize(edgePercent) -- inferred equivalent call

					self._lastSavedOverscan = Vector2.new(UserGameSettings.Overscan.x, UserGameSettings.Overscan.y)
					UserGameSettings.Overscan = Vector2.new(1, 1)
				end
			elseif gameOptions.OverscanPX > 0 and gameOptions.OverscanPY > 0 then
				edgePercent = Vector2.new(gameOptions.OverscanPX, gameOptions.OverscanPY)
				edgePercent = getCurrentEdgePercent(edgePercent) -- inferred equivalent call
				currentEdgeSize = getCurrentEdgeSize(edgePercent) -- inferred equivalent call

				self._lastSavedOverscan = Vector2.new(gameOptions.OverscanPX, gameOptions.OverscanPY)
				gameOptions.OverscanPX = 1
				gameOptions.OverscanPY = 1
			end
		end)
	end

	self._stickPosition = vector2_4
	self._edgePercent = edgePercent
	self._lastUpdate = nil
	self._acceleration = 1
	self._seenAPressed = false

	self.state = { currentSize = currentEdgeSize }
end

function Edges:render()
	return React.createElement("Frame", {
		Size = UDim2.new(0, self.state.currentSize.X, 0, self.state.currentSize.Y),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
	}, {
		SelectionImage = React.createElement("ImageLabel", {
			Size = UDim2.new(1, 2, 1, 2),
			Position = UDim2.new(0, -1, 0, -1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(21, 21, 41, 41),
			Image = "rbxasset://textures/ui/Shell/ScreenAdjustment/ScreenRangeOverlay.png",
		}),

		TopLeft = React.createElement(EdgeImage, {
			Rotation = 0,
			Position = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 0),
		}),

		TopRight = React.createElement(EdgeImage, {
			Rotation = 90,
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
		}),

		BottomRight = React.createElement(EdgeImage, {
			Rotation = 180,
			Position = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(1, 1),
		}),

		BottomLeft = React.createElement(EdgeImage, {
			Rotation = 270,
			Position = UDim2.new(0, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
		}),

		Render = React.createElement(RenderStep, {
			name = "UpdateAdjustmentScreen",
			priority = Enum.RenderPriority.Input.Value,
			callback = self.onRenderStep,
		}),

		AdjustConnectorThumbstick = React.createElement(ContextActionEvent, {
			name = "ThumbstickAdjustmentScreen",
			callback = self.onAdjustThumbstick,
			binds = { Enum.KeyCode.Thumbstick2 },
		}),

		SuspendedCn = PlatformService and React.createElement(ExternalEventConnection, {
			event = PlatformService.Suspended,
			callback = self.onSuspended,
		}),
	})
end

return Edges