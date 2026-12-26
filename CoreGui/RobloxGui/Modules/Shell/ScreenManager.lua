local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui.RobloxGui
local Modules = RobloxGui:FindFirstChild("Modules")
local Shell = Modules:FindFirstChild("Shell")

local Analytics = require(script.Parent.Analytics)
local AppState = require(script.Parent.AppState)
local GlobalSettings = require(script.Parent.GlobalSettings)
local ScreenItem = require(script.Parent.Models.ScreenItem)
local PageHeartbeatTimer = require(script.Parent.PageHeartbeatTimer)
local InsertScreen = require(script.Parent.Actions.InsertScreen)
local RemoveScreen = require(script.Parent.Actions.RemoveScreen)
local contentHistory = require(Shell.XboxPrimaryNav:FindFirstChild("contentHistory"))
local GetFIntXboxPrimaryNavABLogging = require(Shell.Flags.GetFIntXboxPrimaryNavABLogging)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local ScreenManager = {}

local valuesByKey = {}

local screenGuis = { RobloxGui }

local function getScreenPriority(screen) -- 1 equivalent call inferred from this helper
	local priority = GlobalSettings.DefaultPriority
	if screen.GetPriority ~= nil then
		priority = screen:GetPriority()
	end
	return priority
end

local function setRBXEventStream_Screen(screen, status)
	if screen and type(screen.GetAnalyticsInfo) == "function" then
		local analyticsInfo = screen:GetAnalyticsInfo()
		if type(analyticsInfo) == "table" and analyticsInfo[Analytics.WidgetNames("WidgetId")] then
			analyticsInfo.Status = status
			Analytics.SetRBXEventStream("Widget", analyticsInfo)
		end
	end
end

function ScreenManager:GetScreenGuiByPriority(count)
	count = math.max(1, count)
	if not screenGuis[count] then
		for i = 1, count do
			if not screenGuis[i] then
				screenGuis[i] = Create("ScreenGui")(
					{
						Name = "AppShell" .. tostring(i),
						Parent = CoreGui,
					}
				)
			end
		end
	end
	return screenGuis[count]
end

function ScreenManager:OpenScreen(screen, hidePrevious)
	if hidePrevious == nil then
		hidePrevious = true
	end

	local v = { hidePrevious = hidePrevious }

	local text = tostring(screen)
	valuesByKey[text] = {
		screen = screen,
		isShown = false,
	}

	local screenItem = ScreenItem.new(text, getScreenPriority(screen), v) -- inferred equivalent call

	if GetFIntXboxPrimaryNavABLogging() > 0 then
		local topScreen = ScreenManager:GetTopScreen()
		if topScreen then
			contentHistory:setLastSelectedContent(topScreen)
		end
	end

	AppState.store:dispatch(InsertScreen(screenItem))
end

function ScreenManager:CloseCurrent(p)
	local screenList = AppState.store:getState().ScreenList
	local screen = #screenList > 0 and screenList[1]

	if not screen or not valuesByKey[screen.id] then
		return
	end

	if p and screen.id ~= tostring(p) then
		return
	end

	AppState.store:dispatch(RemoveScreen(screen))
end

local function handleScreensRemoved(screenList)
	local idSet = {}
	for _, screen in ipairs(screenList) do
		idSet[screen.id] = true
	end

	local keys = {}
	for key, _ in pairs(valuesByKey) do
		if not idSet[key] then
			table.insert(keys, key)
		end
	end

	for _, key in ipairs(keys) do
		local value = valuesByKey[key]
		if value then
			local screen = value.screen

			screen:RemoveFocus()
			screen:Hide()

			if screen.ScreenRemoved then
				screen:ScreenRemoved()
			end

			setRBXEventStream_Screen(screen, "Close")
		end

		valuesByKey[key] = nil
	end
end

local function handleScreensAdded(screenList)
	for i = #screenList, 1, -1 do
		local screen = screenList[i]

		local value = valuesByKey[screen.id]
		if value then
			local screen2 = value.screen
			if i > 1 then
				local hidePrevious = true
				local screen3 = screenList[i - 1]
				if screen3 and screen3.data then
					hidePrevious = screen3.data.hidePrevious
				end

				screen2:RemoveFocus()
				if hidePrevious then
					screen2:Hide()
					value.isShown = false
				end

				if not value.isShown and not hidePrevious then
					screen2:Show()
					value.isShown = true
				end
			else
				if not value.isShown then
					screen2:Show()
					value.isShown = true
					setRBXEventStream_Screen(screen2, "Show")
				end
				screen2:Focus()
				setRBXEventStream_Screen(screen2, "Focus")

				local analyticsInfo = value.screen.GetAnalyticsInfo and value.screen.GetAnalyticsInfo()

				if analyticsInfo then
					PageHeartbeatTimer.onPageChanged(analyticsInfo[Analytics.WidgetNames("WidgetId")])
				end
			end
		end
	end

	Analytics.reportPageChanged()
end

local function update(screenList) -- 1 equivalent call inferred from this helper
	handleScreensRemoved(screenList)
	handleScreensAdded(screenList)
end

AppState.store.changed:connect(function(a, b)
	local screenList = a.ScreenList
	local screenList2 = b.ScreenList

	if screenList == screenList2 then
		return
	end
	update(screenList) -- inferred equivalent call
end)

function ScreenManager:GetTopScreen()
	local screenList = AppState.store:getState().ScreenList
	if screenList and #screenList > 0 then
		local screen = screenList[1]
		return valuesByKey[screen.id].screen
	end

	return nil
end

return ScreenManager