local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetUsersStore = require(Moments.Stores.GetUsersStore)

local Players = game:GetService("Players")

local useSignalState = SignalsReact.useSignalState

return function(userId: number)
	local usersStore = GetUsersStore(false)
	local signalState = useSignalState(usersStore.getUserProfile(tostring(userId)))
	local username = signalState.username

	React.useEffect(function()
		if username ~= nil then
			return
		end

		local flag = false

		task.spawn(function()
			local success, result = pcall(function()
				return Players:GetNameFromUserIdAsync(userId)
			end)
			if success and not flag then
				usersStore.updateUsername(userId, result)
			end
		end)

		return function()
			flag = true
		end
	end, { userId, username, usersStore.updateUsername })

	return username
end