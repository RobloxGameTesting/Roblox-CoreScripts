local parent = script.Parent

local AdSession = require(parent.AdSession)
local types = require(parent.types)

local function createEngineHost(data)
	local v

	local v2 = true
	local currentCallback
	data.visibilityChanged.Event:Connect(function(flag: boolean)
		v2 = flag
		if currentCallback then
			currentCallback(flag)
		end
	end)

	return {
		config = data.ad,
		userId = data.userId,
		experience = data.experience,
		reportResult = function(p)
			v = p

			if p == AdSession.Result.Cancelled then
				data.finished:Fire(p)
			end
		end,
		reportReadyToEnter = function()
			data.finished:Fire(v)
		end,
		requestScreenOrientation = function(p)
			if data.screenOrientationRequested then
				data.screenOrientationRequested:Fire(p)
			end
		end,
		subscribeVisibility = function(callback)
			currentCallback = callback
			if not v2 then
				callback(false)
			end
			return function()
				if currentCallback == callback then
					currentCallback = nil
				end
			end
		end,
	}
end

return { createEngineHost = createEngineHost }