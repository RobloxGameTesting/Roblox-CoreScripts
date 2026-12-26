local function observeAdminStatus(instance, callback, callback2)
	local count = 0
	local userIdChangedConnection
	local lastLocalPlayer
	local lastUserId
	local v
	local currentCount

	local function disconnectUserIdConnection() -- 2 equivalent calls inferred from this helper
		if userIdChangedConnection then
			userIdChangedConnection:Disconnect()
			userIdChangedConnection = nil
		end
	end

	local function refresh() -- 1 equivalent call inferred from this helper
		count += 1
		currentCount = nil
		lastLocalPlayer = nil
		lastUserId = nil
		v = nil
		disconnectUserIdConnection() -- inferred equivalent call

		local localPlayer = instance.LocalPlayer
		if localPlayer then
			userIdChangedConnection = localPlayer:GetPropertyChangedSignal("UserId"):Connect(refresh)
		end
		callback2()
	end

	local function authorize()
		local localPlayer = instance.LocalPlayer
		if not localPlayer or localPlayer.UserId <= 0 then
			return false
		end
		local userId = localPlayer.UserId
		if lastLocalPlayer == localPlayer and lastUserId == userId and v ~= nil then
			return v
		end
		if currentCount == count then
			return false
		end

		local thisCount = count
		currentCount = thisCount
		local success, result = pcall(function()
			return callback(userId)
		end)
		if currentCount == thisCount then
			currentCount = nil
		end

		if thisCount ~= count or instance.LocalPlayer ~= localPlayer or localPlayer.UserId ~= userId then
			return false
		end
		if not success then
			return false
		end

		lastLocalPlayer = localPlayer
		lastUserId = userId
		v = result == true
		return v
	end

	local localPlayerChangedConnection = instance:GetPropertyChangedSignal("LocalPlayer"):Connect(refresh)
	refresh() -- inferred equivalent call

	local function disconnect()
		count += 1
		disconnectUserIdConnection() -- inferred equivalent call
		localPlayerChangedConnection:Disconnect()
	end

	return authorize, disconnect
end

return observeAdminStatus