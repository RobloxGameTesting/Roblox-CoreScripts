local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)

local list = {}
local flag = false
local count = 0
local fn

local function completeRequest() -- 2 equivalent calls inferred from this helper
	flag = false
	fn()
end

fn = function()
	if flag then
		return
	end

	local v = table.remove(list, 1)
	while v and v.owner.cancelled do
		v.resolve(nil)
		v = table.remove(list, 1)
	end

	if not v then
		return
	end

	local v2 = v
	flag = true

	local function fn2(p)
		v2.resolve(p)
		completeRequest() -- inferred equivalent call
	end

	local function fn3(err)
		v2.reject(err)
		completeRequest() -- inferred equivalent call
	end

	Promise.try(v2.request):andThen(fn2, fn3)
end

local ChatModerationStatusRefreshCoordinator = {}

function ChatModerationStatusRefreshCoordinator.createOwner()
	return { cancelled = false }
end

function ChatModerationStatusRefreshCoordinator.cancelOwner(self)
	self.cancelled = true
end
function ChatModerationStatusRefreshCoordinator.enqueue(owner, request)
	count += 1
	local generation = count
	local promise = Promise.new(
		function(resolve, reject)
			table.insert(list, {
				owner = owner,
				request = request,
				resolve = resolve,
				reject = reject,
			})
			fn()
		end
	)

	return {
		generation = generation,
		promise = promise,
	}
end
function ChatModerationStatusRefreshCoordinator.isLatestGeneration(p: number): boolean
	return p == count
end

return ChatModerationStatusRefreshCoordinator