local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Signals = require(parent.Signals)

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local GetFFlagMomentsCreationAccurateDirtyTracking = require(MomentsCreation.Flags.GetFFlagMomentsCreationAccurateDirtyTracking)

local createSignal = Signals.createSignal

local function draftsEqual(a, b): boolean
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for k, value in a do
		if b[k] ~= value then
			return false
		end
	end
	for k, v in b do
		if a[k] ~= v then
			return false
		end
	end
	return true
end

local function createEditSession()
	local signal, fn = createSignal(nil)
	local signal2, fn2 = createSignal(false)
	local v

	local function begin(p)
		v = p
		fn(p)
		fn2(false)
	end

	local function update(p)
		fn(p)
		if GetFFlagMomentsCreationAccurateDirtyTracking then
			fn2(not draftsEqual(p, v))
		else
			fn2(true)
		end
	end

	local function commit()
		local result = signal(false)
		v = result
		fn2(false)
		return result
	end

	local function discard()
		fn(v)
		fn2(false)
	end

	return {
		getDraft = signal,
		getIsDirty = signal2,
		begin = begin,
		update = update,
		commit = commit,
		discard = discard,
	}
end

return createEditSession