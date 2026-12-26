local ChromeShared = script:FindFirstAncestor("ChromeShared")

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")
local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

local Cryo = require(CorePackages.Packages.Cryo)

local Service = require(ChromeShared.Service)
local Constants = require(ChromeShared.Unibar.Constants)
local Chrome = require(CorePackages.Workspace.Packages.Chrome)

local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagIntegrationsChromeShortcutTelemetry = require(ChromeShared.Parent.Flags.FFlagIntegrationsChromeShortcutTelemetry)

local Tracker = require(ChromeShared.Analytics.Tracker)

local _ = {
	INACTIVE = 0,
	ACTIVE = 1,
}

local _ = {
	NONE = 0,
	STARTED = 1,
	DRAGGED = 2,
}

local ChromeAnalytics = ({})
ChromeAnalytics.__index = ChromeAnalytics

local function getDynamicEventProps()
	local currentScreenOrientation = "Unknown"
	if playerGui then
		currentScreenOrientation = Constants.ANALYTICS.SCREEN_ORIENTATION_MAP[playerGui.CurrentScreenOrientation]
			or tostring(playerGui.CurrentScreenOrientation)
	end
	local lastInputType = Constants.ANALYTICS.INPUT_TYPE_MAP[UserInputService:GetLastInputType()]
		or tostring(UserInputService:GetLastInputType())

	return {
		screen_orientation = currentScreenOrientation,
		last_input_device = lastInputType,
	}
end

local function getTrackerName(p: string, p2) -- 27 equivalent calls inferred from this helper
	return p .. p2
end

local function getIntegration(key) -- 9 equivalent calls inferred from this helper
	return Service:integrations()[key]
end

local function getInteractionSource(integration_id) -- 3 equivalent calls inferred from this helper
	if isSideSheetEnabled and Service:withinOpenSideSheet(integration_id) then
		return "sidesheet"
	end
	if Service:withinCurrentSubmenu(integration_id) then
		return (Service:currentSubMenu():get())
	end
	if Service:withinCurrentTopLevelMenu(integration_id) then
		return "unibar"
	end
	return "unknown"
end

function ChromeAnalytics.new()
	local self = setmetatable({
		_target = "client",
		_context = "chrome",
		_defaultProps = {
			screen_width = 0,
			screen_height = 0,
			universeid = tostring(game.GameId),
			placeid = tostring(game.PlaceId),
			sessionid = RbxAnalyticsService:GetSessionId(),
			is_game_menu_opened = false,
		},
		_tracker = Tracker.new(),
	}, ChromeAnalytics)

	if rbxAnalyticsServiceExposePlaySessionId then
		self._defaultProps.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	function self._observeIntegration(integration_id)
		local integration = getIntegration(integration_id) -- inferred equivalent call
		if integration and integration.windowSize then
			self._tracker:set(
				getTrackerName("window_size_", integration_id), -- inferred equivalent call
				integration.windowSize:get()
			)

			integration.windowSize:connect(function(p)
				if typeof(p) ~= "UDim2" then
					return
				end

				local windowSizeValue = integration.windowSize:get()
				local result = self._tracker:get(getTrackerName("window_status_", integration_id)) -- inferred equivalent call
				local trackerName = getTrackerName("window_size_", integration_id) -- inferred equivalent call

				if result == 1 then
					local result2 = self._tracker:get(trackerName)

					if result2 then
						self:onWindowResize(integration_id, windowSizeValue)
					end
					self._tracker:set(trackerName, windowSizeValue)
				end
			end)
		end
	end

	function self._resetWindowTrackers(integration_id)
		self._tracker:reset(getTrackerName("window_dposition_", integration_id)) -- inferred equivalent call
		self._tracker:reset(getTrackerName("window_position_", integration_id)) -- inferred equivalent call
		self._tracker:reset(getTrackerName("window_size_", integration_id)) -- inferred equivalent call
		self._tracker:reset(getTrackerName("window_drag_", integration_id)) -- inferred equivalent call
		self._tracker:reset(getTrackerName("window_status_", integration_id)) -- inferred equivalent call
	end

	function self._defaultWindowTrackers(integration_id)
		self._resetWindowTrackers(integration_id)
		self._tracker:startTime(getTrackerName("window_time_", integration_id)) -- inferred equivalent call
		self._tracker:set(getTrackerName("window_status_", integration_id), 1) -- inferred equivalent call
	end

	function self._sendEvent(p: string, options)
		local joined = Cryo.Dictionary.join(getDynamicEventProps(), self._defaultProps, options or {})
		RbxAnalyticsService:SendEventDeferred(self._target, self._context, p, joined)
	end

	function self._calculateWindowAbsolutePosition(windowPosition: UDim2, windowSizeValue: UDim2): Vector2
		local screen_width = self._defaultProps.screen_width
		local screen_height = self._defaultProps.screen_height
		return Vector2.new(
			windowPosition.X.Scale * screen_width + windowPosition.X.Offset - windowSizeValue.Width.Offset / 2,
			windowPosition.Y.Scale * screen_height + windowPosition.Y.Offset - windowSizeValue.Height.Offset / 2
		)
	end

	function self._setWindowLastPosition(integration_id, vector2: Vector2)
		self._tracker:set(getTrackerName("window_position_", integration_id), vector2) -- inferred equivalent call
	end

	GuiService.MenuOpened:Connect(function()
		self._defaultProps.is_game_menu_opened = not self._defaultProps.is_game_menu_opened
	end)

	for _, v in Service:integrations() do
		self._observeIntegration(v.id)
	end

	Service:onIntegrationRegistered():connect(function(p)
		self._observeIntegration(p)
	end)

	Service:onIntegrationActivated():connect(function(integration_id, p)
		if FFlagIntegrationsChromeShortcutTelemetry then
			self:onIconActivated(integration_id, p)
		else
			self:onIconActivated(integration_id)
		end
	end)

	Service:onIntegrationStatusChanged():connect(function(integration_id, p: number)
		local integration = getIntegration(integration_id) -- inferred equivalent call
		if integration and integration.components.Window then
			if p == Service.IntegrationStatus.Window then
				self:onWindowOpened(integration_id)
			else
				self:onWindowClosed(integration_id)
			end
		end
	end)

	return self
end

function ChromeAnalytics:setScreenSize(screenSize: Vector2)
	self._defaultProps.screen_width = screenSize.X
	self._defaultProps.screen_height = screenSize.Y
	return nil
end

function ChromeAnalytics:onIconActivated(integration_id, p)
	local integration = getIntegration(integration_id) -- inferred equivalent call
	if integration then
		local notificationValue = integration.notification:get()
		local notification_count = 0
		if notificationValue.type == "count" then
			notification_count = tonumber(notificationValue.value) or 0
		end

		local is_toggle_on
		if integration.isActivated then
			is_toggle_on = not integration.isActivated:get()
		end

		self._sendEvent(Constants.ANALYTICS.ICON_ACTIVATED, {
			integration_id = integration_id,
			source = getInteractionSource(integration_id), -- inferred equivalent call
			notification_count = notification_count,
			is_toggle_on = is_toggle_on,
			used_shortcut = if FFlagIntegrationsChromeShortcutTelemetry and p then p.fromShortcut or false else nil,
		})
	end

	return nil
end

function ChromeAnalytics:onIconTouchBegan(input)
	self._tracker:set(getTrackerName("icon_drag_", input), 1) -- inferred equivalent call
	return nil
end

function ChromeAnalytics:onIconDrag(integration_id)
	local trackerName = getTrackerName("icon_drag_", integration_id) -- inferred equivalent call
	local result = self._tracker:get(trackerName)
	if result == 1 then
		self._tracker:set(trackerName, 2)
		self._sendEvent(Constants.ANALYTICS.ICON_DRAG_START, {
			integration_id = integration_id,
			source = getInteractionSource(integration_id), -- inferred equivalent call
		})
	end
	return nil
end

function ChromeAnalytics:onIconTouchEnded(integration_id, vector: Vector2, will_reposition: boolean)
	local trackerName = getTrackerName("icon_drag_", integration_id) -- inferred equivalent call
	local result = self._tracker:get(trackerName)
	local integration = getIntegration(integration_id) -- inferred equivalent call

	if integration and integration.windowSize and result == 2 then
		self._tracker:reset(trackerName)
		self._setWindowLastPosition(integration_id, vector)
		local windowSizeValue = integration.windowSize:get()

		self._sendEvent(Constants.ANALYTICS.ICON_DRAG_END, {
			integration_id = integration_id,
			source = getInteractionSource(integration_id), -- inferred equivalent call
			window_position_x = vector.X,
			window_position_y = vector.Y,
			window_width = windowSizeValue.Width.Offset,
			window_height = windowSizeValue.Height.Offset,
			will_reposition = will_reposition,
		})
	end
	return nil
end

function ChromeAnalytics:onWindowOpened(integration_id)
	local integration = getIntegration(integration_id) -- inferred equivalent call
	local result = self._tracker:get(getTrackerName("window_status_", integration_id)) -- inferred equivalent call

	if integration and result ~= 1 then
		self._defaultWindowTrackers(integration_id)
		local trackerName = getTrackerName("window_dposition_", integration_id) -- inferred equivalent call
		if not self._tracker:get(trackerName) and integration.windowSize then
			local windowSizeValue = integration.windowSize:get()
			if windowSizeValue then
				local windowPosition = Service:windowPosition(integration.id)
					or integration.startingWindowPosition
					or UDim2.fromOffset(0, 0)
				local windowAbsolutePosition = self._calculateWindowAbsolutePosition(windowPosition, windowSizeValue)
				self:setWindowDefaultPosition(integration_id, windowAbsolutePosition)
			end
		end

		self._sendEvent(Constants.ANALYTICS.WINDOW_OPENED, { integration_id = integration_id })
	end
	return nil
end

function ChromeAnalytics:onWindowClosed(integration_id)
	local result = self._tracker:get(getTrackerName("window_status_", integration_id)) -- inferred equivalent call
	if result == 1 then
		self._sendEvent(Constants.ANALYTICS.WINDOW_CLOSED, {
			integration_id = integration_id,
			total_open_time = self._tracker:finishTime(getTrackerName("window_time_", integration_id)), -- inferred equivalent call
		})
		self._resetWindowTrackers(integration_id)
	end
	return nil
end

function ChromeAnalytics:onWindowTouchBegan(input, _: Vector2)
	local integration = getIntegration(input) -- inferred equivalent call
	if integration and integration.windowSize then
		self._tracker:set(getTrackerName("window_drag_", input), 1) -- inferred equivalent call
	end
	return nil
end

function ChromeAnalytics:onWindowDrag(integration_id, vector: Vector3)
	local trackerName = getTrackerName("window_drag_", integration_id) -- inferred equivalent call
	local result = self._tracker:get(trackerName)
	local integration = getIntegration(integration_id) -- inferred equivalent call

	if integration and integration.windowSize and result == 1 then
		local trackerVector = self._tracker:get(getTrackerName("window_position_", integration_id)) -- inferred equivalent call

		if trackerVector then
			local vector2 = Vector2.new(vector.X - trackerVector.X, vector.Y - trackerVector.Y)

			if vector2.X ~= 0 or vector2.Y ~= 0 then
				self._tracker:set(trackerName, 2)
				local windowSizeValue = integration.windowSize:get()

				local result2 = self._tracker:get(getTrackerName("window_dposition_", integration_id)) -- inferred equivalent call

				self._sendEvent(Constants.ANALYTICS.WINDOW_DRAG_START, {
					integration_id = integration_id,
					position_x = trackerVector.X,
					position_y = trackerVector.Y,
					width = windowSizeValue.Width.Offset,
					height = windowSizeValue.Height.Offset,
					is_starting_position = result2 == trackerVector,
				})
			end
		end
	end
	return nil
end

function ChromeAnalytics:onWindowTouchEnded(integration_id, vector: Vector2, will_autoposition: boolean)
	local result = self._tracker:get(getTrackerName("icon_drag_", integration_id)) -- inferred equivalent call
	local integration = getIntegration(integration_id) -- inferred equivalent call

	if result == 2 then
		return self:onIconTouchEnded(integration_id, vector, will_autoposition)
	end
	local trackerName = getTrackerName("window_drag_", integration_id) -- inferred equivalent call
	local result2 = self._tracker:get(trackerName)

	if integration and integration.windowSize and result2 == 2 then
		local windowSizeValue = integration.windowSize:get()
		self._tracker:reset(trackerName)
		self._setWindowLastPosition(integration_id, vector)
		self._sendEvent(Constants.ANALYTICS.WINDOW_DRAG_END, {
			integration_id = integration_id,
			position_x = vector.X,
			position_y = vector.Y,
			width = windowSizeValue.Width.Offset,
			height = windowSizeValue.Height.Offset,
			will_autoposition = will_autoposition,
		})
	end
	return nil
end

function ChromeAnalytics:setWindowDefaultPosition(integration_id, windowAbsolutePosition: Vector2)
	self._tracker:set(getTrackerName("window_dposition_", integration_id), windowAbsolutePosition) -- inferred equivalent call
	self._setWindowLastPosition(integration_id, windowAbsolutePosition)
	return nil
end

function ChromeAnalytics:onWindowResize(integration_id, windowSizeValue: UDim2)
	local integration = getIntegration(integration_id) -- inferred equivalent call
	if integration and integration.windowSize then
		local trackerName = getTrackerName("window_size_", integration_id) -- inferred equivalent call
		local trackerName2 = getTrackerName("window_position_", integration_id) -- inferred equivalent call
		local result = self._tracker:get(trackerName)
		local vector = self._tracker:get(trackerName2)

		local vector2
		if vector then
			local v = (result.Height.Offset - windowSizeValue.Height.Offset) / 2
			local v2 = (result.Width.Offset - windowSizeValue.Width.Offset) / 2

			vector2 = Vector2.new(
				vector.X + v2,
				vector.Y + v
			)
		end

		if vector2 then
			self._setWindowLastPosition(integration_id, vector2)
		end

		self._tracker:set(trackerName, windowSizeValue)

		self._sendEvent(Constants.ANALYTICS.WINDOW_RESIZE, {
			integration_id = integration_id,
			previous_position_x = vector and vector.X or nil,
			previous_position_y = vector and vector.Y or nil,
			previous_width = result and result.Width.Offset or nil,
			previous_height = result and result.Height.Offset or nil,
			current_position_x = vector2 and vector2.X or nil,
			current_position_y = vector2 and vector2.Y or nil,
			current_width = windowSizeValue.Width.Offset,
			current_height = windowSizeValue.Height.Offset,
		})
	end
	return nil
end

ChromeAnalytics.default = ChromeAnalytics.new()
return ChromeAnalytics