local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux

local Package = script.Parent.Parent.Parent

local SetFriendStatus = require(Package.Actions.SetFriendStatus)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)

local FriendStatusConnector = Roact.PureComponent:extend("FriendStatusConnector")

function FriendStatusConnector:init()
	self.state = { localPlayer = Players.LocalPlayer }
end

function FriendStatusConnector:render()
	local elements = {
		PlayerAdded = Roact.createElement(ExternalEventConnection, {
			event = Players.PlayerAdded,
			callback = function(localPlayer)
				if localPlayer == Players.LocalPlayer then
					self:setState({ localPlayer = localPlayer })
				else
					self.props.setFriendStatus(localPlayer.UserId, Enum.FriendStatus.Unknown)
				end
			end,
		}),

		PlayerRemoving = Roact.createElement(ExternalEventConnection, {
			event = Players.PlayerRemoving,
			callback = function(player)
				self.props.setFriendStatus(player.UserId, nil)
			end,
		}),
	}

	if self.state.localPlayer then
		elements.FriendStatusChanged = Roact.createElement(ExternalEventConnection, {
			event = Players.LocalPlayer.FriendStatusChanged,
			callback = function(player, p)
				self.props.setFriendStatus(player.UserId, p)
			end,
		})
	end

	return Roact.createFragment(elements)
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		setFriendStatus = function(userId, p)
			return callback(SetFriendStatus(userId, p))
		end,
	}
end)(FriendStatusConnector)