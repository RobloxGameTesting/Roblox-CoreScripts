local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local parentModule = require(script.Parent)
local Roact = dependencies.Roact
local llama = dependencies.llama

local friendsWithPresence = require(script.Parent.friendsWithPresence)

return function(p)
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		frame = Roact.createElement("Frame", {
			Size = UDim2.new(0, 150, 0, 0),
			BackgroundTransparency = 1,
		}, {
			layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
			}),
			OnlineFriend = Roact.createElement(
				parentModule,
				llama.Dictionary.join(p, { user = friendsWithPresence.OnlineFriend })
			),
			DeletedFriend = Roact.createElement(
				parentModule,
				llama.Dictionary.join(p, { user = friendsWithPresence.DeletedFriend })
			),
			OfflineFriend = Roact.createElement(
				parentModule,
				llama.Dictionary.join(p, { user = friendsWithPresence.OfflineFriend })
			),
			InGameFriend = Roact.createElement(
				parentModule,
				llama.Dictionary.join(p, { user = friendsWithPresence.InGameFriend })
			),
			InGameWithoutLastLocationFriend = Roact.createElement(
				parentModule,
				llama.Dictionary.join(p, {
					user = friendsWithPresence.InGameWithoutLastLocationFriend,
				})
			),
			InStudioFriend = Roact.createElement(
				parentModule,
				llama.Dictionary.join(p, { user = friendsWithPresence.InStudioFriend })
			),
			InStudioWithoutLastLocationFriend = Roact.createElement(
				parentModule,
				llama.Dictionary.join(p, {
					user = friendsWithPresence.InStudioWithoutLastLocationFriend,
				})
			),
		}),
	})
end