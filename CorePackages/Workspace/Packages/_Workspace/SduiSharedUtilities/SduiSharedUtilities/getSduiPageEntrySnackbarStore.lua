local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local Signals = require(parent.Signals)

local function createSduiPageEntrySnackbarStore()
	local dict = {}

	local function getSignal(key: string)
		local entry = dict[key]
		if entry then
			return entry.get
		end

		local signal, set = Signals.createSignal(nil)
		dict[key] = {
			get = signal,
			set = set,
		}
		return signal
	end

	local function show(key: string, p)
		local entry = dict[key]
		if entry then
			entry.set(p)
			return
		end
		local signal, set = Signals.createSignal(nil)
		dict[key] = {
			get = signal,
			set = set,
		}
		set(p)
	end

	local function hide(key: string)
		local entry = dict[key]
		if entry then
			entry.set(nil)
			return
		end
		local signal, set = Signals.createSignal(nil)
		dict[key] = {
			get = signal,
			set = set,
		}
		set(nil)
	end

	return {
		getSignal = getSignal,
		show = show,
		hide = hide,
	}
end

local sduiPageEntrySnackbarStore

local function getSduiPageEntrySnackbarStore()
	if sduiPageEntrySnackbarStore == nil then
		sduiPageEntrySnackbarStore = createSduiPageEntrySnackbarStore()
	end
	return sduiPageEntrySnackbarStore
end

return getSduiPageEntrySnackbarStore