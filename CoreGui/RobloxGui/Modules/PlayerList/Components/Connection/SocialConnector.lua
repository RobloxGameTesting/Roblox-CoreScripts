local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local SetPlayerFriendStatus = require(parent2.Actions.SetPlayerFriendStatus)

local EventConnection = require(script.Parent.EventConnection)

local SocialConnector = Roact.PureComponent:extend("SocialConnector")

function SocialConnector:didMount()
	self.mounted = true
end

function SocialConnector:render()
	return Roact.createFragment({
		FriendStatusChangedConnection = Roact.createElement(EventConnection, {
			event = Players.LocalPlayer.FriendStatusChanged,
			callback = function(a, b)
				self.props.setPlayerFriendStatus(a, b)
			end,
		}),
	})
end

function SocialConnector:willUnmount()
	self.mounted = false
end

local function mapDispatchToProps(callback)
	return {
		setPlayerFriendStatus = function(a, b)
			return callback(SetPlayerFriendStatus(a, b))
		end,
	}
end

return RoactRodux.connect(nil, mapDispatchToProps)(SocialConnector)