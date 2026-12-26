local v
local flag = false
local function fn() -- 1 equivalent call inferred from this helper
	if not flag then
		local success, result = pcall(function()
			return game:GetService("AudioFocusService")
		end)
		if success and result then
			v = result
		end
		flag = true
	end
	return v
end

return function(callback)
	local result = fn() -- inferred equivalent call
	if result then
		local focusedContextId = result:GetFocusedContextId()
		callback(focusedContextId)
		local function fn2()
			local focusedContextId2 = result:GetFocusedContextId()
			if focusedContextId ~= focusedContextId2 then
				focusedContextId = focusedContextId2
				callback(focusedContextId)
			end
		end
		result.OnContextRegistered:Connect(fn2)
		result.OnContextUnregistered:Connect(fn2)
		result.OnDeafenVoiceAudio:Connect(fn2)
		result.OnUndeafenVoiceAudio:Connect(fn2)
	end
end