local AppCommonLib = script:FindFirstAncestor("AppCommonLib")
local parent = AppCommonLib.Parent
local Promise = require(parent.Promise)

local AsyncQueueTypes = require(script.Parent.AsyncQueueTypes)

local AsyncQueue = {}

AsyncQueue.__index = AsyncQueue

function AsyncQueue.new()
	local self = { head = Promise.resolve() }
	setmetatable(self, AsyncQueue)
	return self
end

function AsyncQueue:request(callback)
	local bindableEvent = Instance.new("BindableEvent")
	local flag = false
	local flag2 = false

	self.head = self.head:andThen(function()
		return Promise.new(function(resolve)
			if not flag then
				pcall(callback)
			end
			if not flag then
				flag2 = true
				bindableEvent.Event:Wait()
			end
			bindableEvent:Destroy()
			resolve()
		end)
	end)

	local function release()
		if flag2 then
			bindableEvent:Fire()
		else
			flag = true
		end
	end

	return release
end

return AsyncQueue