-- 5 of 5 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local invariant = require(script.Parent.invariant)
local invokeGuardedCallbackImpl = require(script.Parent.invokeGuardedCallbackImpl)

local clearCaughtError

local hasError = false
local caughtError

local hasRethrowError = false
local rethrowError
local reporter = {
	onError = function(message)
		hasError = true
		caughtError = message
	end,
}
local exports = {}

function exports.invokeGuardedCallback(...)
	hasError = false
	caughtError = nil

	invokeGuardedCallbackImpl(reporter, ...)
end

function exports.invokeGuardedCallbackAndCatchFirstError(...)
	exports.invokeGuardedCallback(...)

	if hasError then
		local err = clearCaughtError()

		if not hasRethrowError then
			hasRethrowError = true
			rethrowError = err
		end
	end
end

function exports.rethrowCaughtError()
	if hasRethrowError then
		local err = rethrowError
		hasRethrowError = false
		rethrowError = nil
		error(err)
	end
end

function exports.hasCaughtError()
	return hasError
end

clearCaughtError = function()
	if hasError then
		local err = caughtError
		hasError = false
		caughtError = nil
		return err
	end
	invariant(
		false,
		"clearCaughtError was called but no error was captured. This error is likely caused by a bug in React. Please file an issue."
	)

	return nil
end

exports.clearCaughtError = clearCaughtError

return exports