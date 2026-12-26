local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local options = {
	screen = nil,
	params = nil,
	requestId = 0,
	completedRequestId = 0,
}

local function createExternalNavigationRequestStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(options)

	local function navigateIntoChat(screen: string?, params)
		local result = sessionScopedSignal(false)

		fn({
			screen = if screen ~= nil then screen else result.screen,
			params = if params ~= nil then params else result.params,
			requestId = result.requestId + 1,
			completedRequestId = result.completedRequestId,
		})
	end

	local function completeExternalNavigation(completedRequestId: number)
		local result = sessionScopedSignal(false)
		fn({
			screen = result.screen,
			params = result.params,
			requestId = result.requestId,
			completedRequestId = completedRequestId,
		})
	end

	local function reset()
		fn(options)
	end

	return {
		getRequest = sessionScopedSignal,
		navigateIntoChat = navigateIntoChat,
		completeExternalNavigation = completeExternalNavigation,
		reset = reset,
	}
end

return createExternalNavigationRequestStore