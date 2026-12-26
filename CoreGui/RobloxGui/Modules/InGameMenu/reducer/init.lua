local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Cryo = InGameMenuDependencies.Cryo

local parent = script.Parent

local SetMenuOpen = require(parent.Actions.SetMenuOpen)
local SetMainPageMoreMenuOpen = require(parent.Actions.SetMainPageMoreMenuOpen)
local SetCurrentPage = require(parent.Actions.SetCurrentPage)
local SetScreenSize = require(parent.Actions.SetScreenSize)
local StartLeavingGame = require(parent.Actions.StartLeavingGame)
local CancelLeavingGame = require(parent.Actions.CancelLeavingGame)
local SetControlLayout = require(parent.Actions.SetControlLayout)
local SetRespawning = require(parent.Actions.SetRespawning)
local SetCurrentZone = require(parent.Actions.SetCurrentZone)
local SetControllerBarHeight = require(parent.Actions.SetControllerBarHeight)
local DecrementControllerBar = require(parent.Actions.DecrementControllerBar)
local IncrementControllerBar = require(parent.Actions.IncrementControllerBar)

local navigationReducer = require(script.navigationReducer)
local respawn = require(script.respawn)
local invites = require(script.invites)
local gameInfo = require(script.gameInfo)
local report = require(script.report)
local friends = require(script.friends)
local displayOptions = require(script.displayOptions)
local nativeClosePrompt = require(script.nativeClosePrompt)
local voiceState = require(parent.Parent.VoiceChat.Reducers.voiceState)

local Constants = require(parent.Resources.Constants)
local Controls = require(parent.Resources.Controls)

local functions = {
	[SetMenuOpen.name] = function(p, p2)
		local isMainPageMoreMenuOpen
		if not p2.isMenuOpen then
			isMainPageMoreMenuOpen = false
		end

		return Cryo.Dictionary.join(p, {
			isMenuOpen = p2.isMenuOpen,

			isMainPageMoreMenuOpen = isMainPageMoreMenuOpen,
			currentZone = if p.isMenuOpen ~= p2.isMenuOpen then 1 else nil,
		})
	end,
	[SetMainPageMoreMenuOpen.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { isMainPageMoreMenuOpen = p2.isMainPageMoreMenuOpen })
	end,
	[StartLeavingGame.name] = function(p, _)
		return Cryo.Dictionary.join(p, { leavingGame = true })
	end,

	[CancelLeavingGame.name] = function(p, _)
		return Cryo.Dictionary.join(p, { leavingGame = false })
	end,

	[SetCurrentPage.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			menuPage = p2.newPage,
			isMainPageMoreMenuOpen = false,

			currentZone = if p2.newPage == Constants.InitalPageKey then 0 else 1,
		})
	end,
	[SetControlLayout.name] = function(p, p2)
		local controlLayout = p2.controlLayout

		return Cryo.Dictionary.join(p, { controlLayout = controlLayout })
	end,
	[SetScreenSize.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { screenSize = p2.newScreenSize })
	end,
	[SetRespawning.name] = function(p, p2)
		local isMainPageMoreMenuOpen = not p2.respawning and p.isMainPageMoreMenuOpen

		return Cryo.Dictionary.join(p, { isMainPageMoreMenuOpen = isMainPageMoreMenuOpen })
	end,
	[SetCurrentZone.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { currentZone = p2.zone })
	end,
	[SetControllerBarHeight.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { controllerBarHeight = p2.controllerBarHeight })
	end,
	[IncrementControllerBar.name] = function(p, _)
		return Cryo.Dictionary.join(p, {
			controllerBarCount = p.controllerBarCount + 1,
		})
	end,
	[DecrementControllerBar.name] = function(p, _)
		return Cryo.Dictionary.join(p, {
			controllerBarCount = p.controllerBarCount - 1,
		})
	end,
}

local function reducer(state, p)
	if state == nil then
		state = {
			controlLayout = Controls.ControlLayouts.KEYBOARD,
			isMenuOpen = false,
			leavingGame = false,
			currentZone = nil,
			menuPage = Constants.defaultPageKey,
			voiceState = nil,
			invites = invites(nil, p),
			respawn = respawn(nil, p),
			gameInfo = gameInfo(nil, p),
			friends = friends(nil, p),
			displayOptions = displayOptions(nil, p),
			screenSize = Vector2.new(0, 0),
			recording = false,
			isMainPageMoreMenuOpen = false,
			nativeClosePrompt = nativeClosePrompt(nil, p),
			controllerBarHeight = 0,
			controllerBarCount = 0,
		}
	end

	local fn = functions[p.type]
	if fn ~= nil then
		state = fn(state, p)
	end
	state = navigationReducer(state, p)

	state.respawn = respawn(state.respawn, p)
	state.invites = invites(state.invites, p)
	state.voiceState = voiceState(state.voiceState, p)
	state.gameInfo = gameInfo(state.gameInfo, p)
	state.report = report(state.report, p)
	state.friends = friends(state.friends, p)
	state.displayOptions = displayOptions(state.displayOptions, p)
	state.nativeClosePrompt = nativeClosePrompt(state.nativeClosePrompt, p)

	return state
end

return reducer