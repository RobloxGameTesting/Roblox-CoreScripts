local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local function createInExpBugReportStore()
	local signal, fn = Signals.createSignal(nil)

	local signal2, fn2 = Signals.createSignal(nil)
	local count = 0

	local function open()
		count += 1
		fn2(nil)
		fn(count)
	end

	local function close() -- 1 equivalent call inferred from this helper
		fn(nil)
	end

	local function showResult(flag: boolean)
		local text = flag and "succeeded" or "failed"
		fn2(text)
	end

	local function dismissResult() -- 1 equivalent call inferred from this helper
		fn2(nil)
	end

	return {
		open = open,
		close = close,
		showResult = showResult,
		dismissResult = dismissResult,
		getReportId = signal,
		useReportId = function()
			return SignalsReact.useSignalState(signal)
		end,
		getResult = signal2,
		useResult = function()
			return (SignalsReact.useSignalState(signal2))
		end,
		reset = function()
			close() -- inferred equivalent call
			dismissResult() -- inferred equivalent call
		end,
	}
end

return createInExpBugReportStore