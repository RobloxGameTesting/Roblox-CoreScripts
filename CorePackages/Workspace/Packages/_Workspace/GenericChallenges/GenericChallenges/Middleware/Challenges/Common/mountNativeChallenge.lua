local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local CoreGui = game:GetService("CoreGui")

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local function defaultShutdownGame()
	game:Shutdown()
end

local function defaultMount(p, container)
	local root = ReactRoblox.createRoot(Instance.new("Folder"))
	root:render(ReactRoblox.createPortal(p, container))

	return function()
		root:unmount()
	end
end

local challengeIdSet = {}

return function(data)
	local challengeId = data.challengeId
	if challengeIdSet[challengeId] then
		return
	end
	challengeIdSet[challengeId] = true

	local shutdownGame = data.shutdownGame or defaultShutdownGame
	local container = data.container or CoreGui
	local mount = data.mount or function(p)
		return defaultMount(p, container)
	end

	local function fn() end
	local function teardown()
		challengeIdSet[challengeId] = nil
		fn()
		if data.shutdownOnTeardown then
			shutdownGame()
		end
	end

	local success, result = pcall(mount, data.render(teardown))
	if not success then
		challengeIdSet[challengeId] = nil
		error(result)
	end
	fn = result
end