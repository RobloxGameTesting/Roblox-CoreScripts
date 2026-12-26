local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local DevConsoleMaster = require(CoreGui.RobloxGui.Modules.DevConsoleMaster)

local Package = script.Parent.Parent

local OpenSystemMenu = require(Package.Thunks.OpenSystemMenu)
local CloseMenu = require(Package.Thunks.CloseMenu)
local SetRespawning = require(Package.Actions.SetRespawning)
local SetCurrentPage = require(Package.Actions.SetCurrentPage)
local NavigateBack = require(Package.Actions.NavigateBack)
local SetCurrentZone = require(Package.Actions.SetCurrentZone)

local Pages = require(Package.Components.Pages)
local Constants = require(Package.Resources.Constants)

local function bindMenuActions(object)
	local function toggleMenuFunc(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return
		end

		local state = object:getState()
		local isMenuOpen = state.isMenuOpen

		local page = Pages.pagesByKey[state.menuPage]

		if page and page.isModal then
			object:dispatch(SetCurrentPage(Constants.defaultPageKey))
		elseif isMenuOpen then
			if state.menuPage == Constants.InitalPageKey then
				object:dispatch(OpenSystemMenu(Constants.AnalyticsMenuOpenTypes.Keyboard))
			else
				object:dispatch(CloseMenu)
			end
		else
			object:dispatch(OpenSystemMenu(Constants.AnalyticsMenuOpenTypes.Keyboard))
		end
	end

	ContextActionService:BindCoreAction("ToggleInGameMenu", toggleMenuFunc, false, Enum.KeyCode.Escape)

	ContextActionService:BindCoreAction(
		"ToggleDeveloperConsole",
		function(a, b)
			if a ~= "ToggleDeveloperConsole" then
				return
			end

			if b ~= Enum.UserInputState.Begin then
				return
			end

			DevConsoleMaster:ToggleVisibility()
		end,
		false,
		Enum.KeyCode.F9
	)

	ContextActionService:BindCoreAction(
		"TogglePerformanceStats",
		function(a, b)
			if
				not UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				and not UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			then
				return Enum.ContextActionResult.Pass
			end

			if a ~= "TogglePerformanceStats" then
				return
			end

			if b ~= Enum.UserInputState.Begin then
				return
			end

			UserGameSettings.PerformanceStatsVisible = not UserGameSettings.PerformanceStatsVisible
		end,
		false,
		Enum.KeyCode.F7
	)

	local function leaveGameFunc(_, userInputState, _)
		local state = object:getState()
		if userInputState ~= Enum.UserInputState.Begin or not state.isMenuOpen then
			return Enum.ContextActionResult.Pass
		end

		if Pages.pagesByKey[state.menuPage].isModal then
			return Enum.ContextActionResult.Pass
		end

		object:dispatch(SetCurrentPage(Constants.LeaveGamePromptPageKey))

		return Enum.ContextActionResult.Sink
	end

	ContextActionService:BindCoreAction("LeaveGame", leaveGameFunc, false, Enum.KeyCode.L, Enum.KeyCode.ButtonX)

	local function resetCharacterFunc(_, userInputState, _)
		local state = object:getState()
		if userInputState ~= Enum.UserInputState.Begin or not state.isMenuOpen then
			return Enum.ContextActionResult.Pass
		end

		if not state.respawn.enabled then
			return Enum.ContextActionResult.Pass
		end

		if Pages.pagesByKey[state.menuPage].isModal then
			return Enum.ContextActionResult.Pass
		end

		if state.menuPage == Constants.InitalPageKey then
			return Enum.ContextActionResult.Pass
		end

		object:dispatch(SetRespawning(true))

		return Enum.ContextActionResult.Sink
	end

	ContextActionService:BindCoreAction(
		"ResetCharacter",
		resetCharacterFunc,
		false,
		Enum.KeyCode.R,
		Enum.KeyCode.ButtonY
	)

	local function navigateBackFunc(_, userInputState, _)
		local state = object:getState()
		local parentPage = Pages.pagesByKey[state.menuPage].parentPage
		local visibility = DevConsoleMaster:GetVisibility()

		if userInputState ~= Enum.UserInputState.End or not state.isMenuOpen and not visibility then
			return Enum.ContextActionResult.Pass
		end

		if visibility then
			DevConsoleMaster:SetVisibility(false)
		elseif parentPage == nil and not state.respawn.dialogOpen then
			object:dispatch(CloseMenu)
		else
			object:dispatch(NavigateBack())
		end

		return Enum.ContextActionResult.Sink
	end

	ContextActionService:BindCoreAction("NavigateBack", navigateBackFunc, false, Enum.KeyCode.ButtonB)

	local function canBumperSwitch() -- 2 equivalent calls inferred from this helper
		local state = object:getState()
		return state.menuPage ~= "Controls"
			and state.isMenuOpen
			and not state.respawn.dialogOpen
			and not state.report.dialogOpen
			and not state.report.reportSentOpen
	end

	ContextActionService:BindCoreAction(
		"LeftBumperSwitchToZone0",
		function(_, userInputState, _)
			if userInputState == Enum.UserInputState.Begin and canBumperSwitch() then -- inferred equivalent call
				object:dispatch(SetCurrentZone(0))
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		Enum.KeyCode.ButtonL1
	)

	ContextActionService:BindCoreAction(
		"RightBumperSwitchToZone1",
		function(_, userInputState, _)
			if userInputState == Enum.UserInputState.Begin and canBumperSwitch() then -- inferred equivalent call
				object:dispatch(SetCurrentZone(1))
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		Enum.KeyCode.ButtonR1
	)
end

return bindMenuActions