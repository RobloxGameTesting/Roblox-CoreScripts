local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local CoreGuiCommon = require(parent.CoreGuiCommon)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local LeaderboardStore = require(parent.LeaderboardStore)

local ScrollView = Foundation.ScrollView

local PlayerListVisibilityStore = require(Package.Common.PlayerListVisibilityStore)
local PlayerContextualMenuStore = require(Package.Common.PlayerContextualMenuStore)
local TeamListView = require(Package.Components.Presentation.TeamListView)
local useGamepadStickScroll = CoreGuiCommon.Hooks.useGamepadStickScroll
local FFlagFixLeaderboardFocusError = require(Package.Flags.FFlagFixLeaderboardFocusError)

local function isGamepad(): boolean -- 1 equivalent call inferred from this helper
	return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
end

local function ConsoleFocusScrollView(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(nil)

	local signalState = SignalsReact.useSignalState(PlayerListVisibilityStore.getEffectiveVisible)
	local signalState2 = SignalsReact.useSignalState(PlayerContextualMenuStore.getMenuData)
	local flag = signalState2 ~= nil

	local enabled = signalState and not flag
	local allTeams = props.allTeams
	local v = if props.isGamepadOverride ~= nil then props.isGamepadOverride else isGamepad() -- inferred equivalent call

	local scrollingFrameRef = props.scrollViewProps.scrollingFrameRef
	local scrollingFrameRef2 = React.useCallback(function(current)
		ref3.current = current
		if typeof(scrollingFrameRef) == "function" then
			scrollingFrameRef(current)
		elseif scrollingFrameRef ~= nil then
			scrollingFrameRef.current = current
		end
	end, { ref3, scrollingFrameRef })

	useGamepadStickScroll({
		actionName = "RbxPlayerListReskinGamepadStickScroll",
		scrollingFrameRef = if FFlagFixLeaderboardFocusError then ref3 else ref2,
		enabled = enabled,
		contextActionServiceOverride = props.contextActionServiceOverride,
		runServiceOverride = props.runServiceOverride,
	})

	local ref4 = React.useRef(Enum.OverrideMouseIconBehavior.None)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(false)
	local ref7 = React.useRef(false)

	local function restoreHud() -- 2 equivalent calls inferred from this helper
		if not ref7.current then
			return
		end
		UserInputService.OverrideMouseIconBehavior = ref4.current
		ref4.current = Enum.OverrideMouseIconBehavior.None
		local selectedCoreObject = GuiService.SelectedCoreObject
		if selectedCoreObject and ref2.current and selectedCoreObject:IsDescendantOf(ref2.current) then
			GuiService.SelectedCoreObject = ref5.current
		end
		ref5.current = nil
		ref7.current = false
		ref6.current = false
	end

	local function releaseRosterSelection() -- 2 equivalent calls inferred from this helper
		local selectedCoreObject = GuiService.SelectedCoreObject
		if selectedCoreObject and ref2.current and selectedCoreObject:IsDescendantOf(ref2.current) then
			GuiService.SelectedCoreObject = nil
		end
		ref6.current = false
	end

	React.useEffect(function()
		if not signalState then
			restoreHud() -- inferred equivalent call
			return function() end
		end

		if flag then
			releaseRosterSelection() -- inferred equivalent call
			return function() end
		end

		if not ref6.current and v and ref.current then
			if not ref7.current then
				ref5.current = GuiService.SelectedCoreObject
				ref4.current = UserInputService.OverrideMouseIconBehavior
				ref7.current = true
			end
			GuiService.SelectedCoreObject = ref.current
			UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceHide
			ref6.current = true
		end

		return function()
			if not PlayerListVisibilityStore.getEffectiveVisible(false) then
				restoreHud() -- inferred equivalent call
			elseif PlayerContextualMenuStore.getMenuData(false) ~= nil then
				releaseRosterSelection() -- inferred equivalent call
			end
		end
	end, { signalState, flag, v })

	React.useEffect(function()
		if not enabled or not v or not ref.current then
			return
		end
		if ref6.current then
			GuiService.SelectedCoreObject = ref.current
		else
			if not ref7.current then
				ref5.current = GuiService.SelectedCoreObject
				ref4.current = UserInputService.OverrideMouseIconBehavior
				ref7.current = true
			end
			GuiService.SelectedCoreObject = ref.current
			UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceHide
			ref6.current = true
		end
	end, { enabled, allTeams, v })

	React.useEffect(function()
		if not enabled then
			return function() end
		end
		ContextActionService:BindCoreAction(
			"RbxPlayerListReskinGamepadClose",
			function(_, userInputState, _)
				if userInputState ~= Enum.UserInputState.Begin then
					return Enum.ContextActionResult.Pass
				end

				PlayerContextualMenuStore.closeContextMenu()
				PlayerListVisibilityStore.setVisible(false)
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.KeyCode.ButtonB
		)
		return function()
			ContextActionService:UnbindCoreAction("RbxPlayerListReskinGamepadClose")
		end
	end, { enabled })

	local leaderboardStore = props.leaderboardStore
	local statColumns = props.statColumns
	local statWidth = props.statWidth
	local rowHeight = props.rowHeight
	local columnHeaderHeight = props.columnHeaderHeight
	local hasNonNeutralTeams = props.hasNonNeutralTeams
	local localPlayer = props.localPlayer
	local onActivated = props.onActivated

	local keys = {}
	for key, allTeam in pairs(allTeams) do
		if allTeam then
			table.insert(keys, key)
		end
	end
	table.sort(keys, function(a, b): boolean
		if a == "Neutral" and b ~= "Neutral" then
			return false
		elseif b == "Neutral" and a ~= "Neutral" then
			return true
		end
		local allTeam = allTeams[a]
		local allTeam2 = allTeams[b]
		local order = if allTeam and allTeam.order then allTeam.order(false) else 0
		local order2 = if allTeam2 and allTeam2.order then allTeam2.order(false) else 0
		if order ~= order2 then
			return order < order2
		end
		return tostring(a) < tostring(b)
	end)

	local flag2 = false
	local children = {}
	for _, key in ipairs(keys) do
		local teamEntry = allTeams[key]
		local hasKey = teamEntry and teamEntry.players and next(teamEntry.players.getAllData(false)) ~= nil
		local firstRowRefForward
		if not flag2 and hasKey then
			firstRowRefForward = ref
			flag2 = true
		end
		children[`Team_{tostring(key)}`] = React.createElement(TeamListView, {
			teamEntry = teamEntry,
			isNeutral = key == "Neutral",
			hasNonNeutralTeams = hasNonNeutralTeams,
			leaderboardStore = leaderboardStore,
			statColumns = statColumns,
			statWidth = statWidth,
			rowHeight = rowHeight,
			columnHeaderHeight = columnHeaderHeight,
			onActivated = onActivated,
			localPlayer = localPlayer,
			firstRowRefForward = firstRowRefForward,
		})
	end

	local clone = table.clone(props.scrollViewProps)
	clone.ref = ref2
	if FFlagFixLeaderboardFocusError then
		clone.scrollingFrameRef = scrollingFrameRef2
	end

	return React.createElement(ScrollView, clone, children)
end

return ConsoleFocusScrollView