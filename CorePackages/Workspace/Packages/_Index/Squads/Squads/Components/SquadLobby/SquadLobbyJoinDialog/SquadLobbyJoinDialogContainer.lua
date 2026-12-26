local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local React = require(parent.React)

local SquadLobbyJoinDialogView = require(script.Parent.SquadLobbyJoinDialogView)
local useSquadLobbyJoinDialogViewModel = require(script.Parent.useSquadLobbyJoinDialogViewModel)

local function SquadLobbyJoinDialogContainer(p)
	local squadLobbyJoinDialogViewModel = useSquadLobbyJoinDialogViewModel(p)
	return React.createElement(SquadLobbyJoinDialogView, squadLobbyJoinDialogViewModel)
end

return SquadLobbyJoinDialogContainer