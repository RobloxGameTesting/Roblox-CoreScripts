local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local React = require(parent.React)

local SquadLobbyUserOverflowMenuView = require(script.Parent.SquadLobbyUserOverflowMenuView)
local useSquadLobbyUserOverflowMenuViewModel = require(script.Parent.useSquadLobbyUserOverflowMenuViewModel)

local function SquadLobbyUserOverflowMenuContainer(p)
	local squadLobbyUserOverflowMenuViewModel = useSquadLobbyUserOverflowMenuViewModel(p)
	return React.createElement(SquadLobbyUserOverflowMenuView, squadLobbyUserOverflowMenuViewModel)
end

return SquadLobbyUserOverflowMenuContainer