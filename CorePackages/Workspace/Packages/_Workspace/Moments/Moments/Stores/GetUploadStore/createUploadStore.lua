local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function createUploadStore()
	local signal, fn = createSignal("Idle")
	local signal2, fn2 = createSignal(nil)
	local signal3, fn3 = createSignal(nil)

	local function setUploading()
		fn("Uploading")
		fn2(nil)
		fn3(nil)
	end

	local function setSuccess(success)
		fn("Success")
		fn2(nil)
		fn3(success)
	end

	local function setFailed(failed: string)
		fn("Failed")
		fn2(failed)
		fn3(nil)
	end

	local function reset()
		fn("Idle")
		fn2(nil)
		fn3(nil)
	end

	return {
		getState = signal,
		getErrorKind = signal2,
		getUploadedMoment = signal3,
		setUploading = setUploading,
		setSuccess = setSuccess,
		setFailed = setFailed,
		reset = reset,
	}
end

return createUploadStore