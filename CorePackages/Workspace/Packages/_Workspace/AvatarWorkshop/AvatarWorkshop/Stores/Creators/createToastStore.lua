local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local function createToastStore()
	local signal, fn = createSignal(nil)
	local signal2, fn2 = createSignal(nil)
	local count = 0

	local function show(p)
		local result = signal(false)
		count += 1
		local v = count
		fn(p)
		fn2(v)
		if result and result.onDismiss then
			result.onDismiss()
		end
		return v
	end

	local function dismiss(p: number) -- 1 equivalent call inferred from this helper
		if signal2(false) == p then
			fn(nil)
			fn2(nil)
		end
	end

	local function expire(p: number)
		local result = signal(false)
		if signal2(false) ~= p or result == nil then
			return
		end
		dismiss(p) -- inferred equivalent call
		if result.onDismiss then
			result.onDismiss()
		end
	end

	return {
		getToast = signal,
		getToastId = signal2,
		show = show,
		dismiss = dismiss,
		expire = expire,
	}
end

return createToastStore