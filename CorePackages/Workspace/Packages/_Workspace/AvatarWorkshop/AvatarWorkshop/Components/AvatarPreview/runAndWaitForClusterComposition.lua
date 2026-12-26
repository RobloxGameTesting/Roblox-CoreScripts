local AvatarPreviewConstants = require(script.Parent.AvatarPreviewConstants)

local function runAndWaitForClusterComposition(object, callback, timeout: number?, callback2)
	local done = false
	local flag = false
	local thread

	local function finish() -- 1 equivalent call inferred from this helper
		if done then
			return
		end
		done = true
		if thread then
			task.spawn(thread)
		end
	end

	local connection = object:Connect(finish)

	local success, result = pcall(function()
		callback()
		return nil
	end)

	if success and not done and (callback2 == nil or callback2()) then
		local thread2 = task.delay(
			timeout or AvatarPreviewConstants.ClusterCompositionTimeoutSeconds,
			function()
				flag = true
				finish() -- inferred equivalent call
			end
		)
		thread = coroutine.running()
		coroutine.yield()

		if not flag then
			task.cancel(thread2)
		end
	end

	connection:Disconnect()

	if not success then
		error(result, 0)
	end
end

return runAndWaitForClusterComposition