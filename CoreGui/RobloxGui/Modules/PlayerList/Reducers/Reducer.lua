local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)

local DisplayOptions = require(script.Parent.DisplayOptions)
local ScreenSize = require(script.Parent.ScreenSize)
local Settings = require(script.Parent.Settings)
local GameStats = require(script.Parent.GameStats)

local Teams = require(script.Parent.Teams)
local TeamNames = require(script.Parent.TeamNames)
local TeamColors = require(script.Parent.TeamColors)

local Players = require(script.Parent.Players)
local PlayerStats = require(script.Parent.PlayerStats)
local PlayerTeam = require(script.Parent.PlayerTeam)
local PlayerIconInfo = require(script.Parent.PlayerIconInfo)
local PlayerRelationship = require(script.Parent.PlayerRelationship)

local PlayerDropDown = require(script.Parent.PlayerDropDown)
local PlayerKeys = require(script.Parent.PlayerKeys)

local FFlagPlayerListDropDownGuardMissingRelationship = require(script.Parent.Parent.Flags.FFlagPlayerListDropDownGuardMissingRelationship)

local combinedReducers = Rodux.combineReducers({
	displayOptions = DisplayOptions,
	screenSize = ScreenSize,
	settings = Settings,
	gameStats = GameStats,
	teams = Teams,
	teamNames = TeamNames,
	teamColors = TeamColors,
	players = Players,
	playerStats = PlayerStats,
	playerTeam = PlayerTeam,
	playerIconInfo = PlayerIconInfo,
	playerRelationship = PlayerRelationship,
	playerDropDown = PlayerDropDown,
})

local function Reducer(p, p2)
	local result = combinedReducers(p, p2)

	result.playerKeys = PlayerKeys(p and p.playerKeys or nil, p2, result)

	if FFlagPlayerListDropDownGuardMissingRelationship then
		local selectedPlayer = result.playerDropDown.selectedPlayer
		if selectedPlayer and result.playerRelationship[selectedPlayer.UserId] == nil then
			result.playerDropDown = { isVisible = false, selectedPlayer = nil }
		end
	end

	return result
end

return Reducer