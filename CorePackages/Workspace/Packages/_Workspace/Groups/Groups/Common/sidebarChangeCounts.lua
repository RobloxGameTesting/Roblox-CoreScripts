local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local DataHydration = require(parent.DataHydration)
local Promise = require(parent.Promise)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local Signals = require(parent.Signals)

local fetchGroupSduiPage = require(script.Parent.fetchGroupSduiPage)
local getGroupSduiPageConfig = require(script.Parent.getGroupSduiPageConfig)
local Types = require(script.Parent.Types)

local dict = {}

local dict2 = {}

local signal, fn = Signals.createSignal(0)
local dict3 = {}

local computed = Signals.createComputed(function(p)
	return DataHydration.Group.getGroupInfoStore(p).membershipChangeCount(p)
end)
local valuesByKey = {}

local function readCount() -- 3 equivalent calls inferred from this helper
	return DataHydration.Group.getGroupInfoStore(false).membershipChangeCount(false)
end

local function fetchCounted(p, loadTimer, flag: boolean?, p2: number?, callback)
	local configKey = p.configKey
	local count = if SduiSharedUtilities.getSduiApiStore().isInFlight(configKey) then nil else readCount() -- inferred equivalent call
	local v = if count ~= nil and callback then callback(false) else nil
	local promise = fetchGroupSduiPage(p, loadTimer, flag, p2):andThen(function()
		if count ~= nil then
			dict[configKey] = count
		end
		if v ~= nil then
			dict2[configKey] = v
		end
	end, function() end)
	return promise, count == nil
end

local function settleWaiters(p, object)
	local waiters = p.waiters
	p.waiters = {}
	for _, waiter in waiters do
		object:finally(waiter)
	end
end

local SidebarChangeCounts = {}

function SidebarChangeCounts.isOutdated(key: string): boolean
	local entry = dict[key]
	return entry ~= nil and entry ~= readCount() -- inferred equivalent call
end
SidebarChangeCounts.readMembershipChangeCount = computed
SidebarChangeCounts.fetchCounted = fetchCounted

function SidebarChangeCounts.fetchRefresh(p, callback)
	local loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer(p.surfaceKey)
	loadTimer.start("refresh")
	local counted, v = fetchCounted(p, loadTimer, true, nil, callback)
	return counted:finally(loadTimer.logRefreshComplete), v
end

function SidebarChangeCounts.missedWebViewReturn(key: string, p: number): boolean
	local entry = dict2[key]
	return entry ~= nil and entry ~= p
end

function SidebarChangeCounts.answerMembershipChanges(key: string, refresh)
	local v = valuesByKey[key]
	if not v then
		local v2 = {
			changeCount = readCount(), -- inferred equivalent call
			promise = Promise.resolve(),
			refreshes = {},
			waiters = {},
			dispose = function() end,
		}
		v2.dispose = Signals.createEffect(function(p)
			local changeCount = computed(p)
			if changeCount == v2.changeCount then
				return
			end
			v2.changeCount = changeCount
			v2.promise = v2.refreshes[#v2.refreshes]()
			settleWaiters(v2, v2.promise)
		end)
		valuesByKey[key] = v2
		v = v2
	end
	local v2 = v
	table.insert(v2.refreshes, refresh)
	return function()
		local index = table.find(v2.refreshes, refresh)
		if index then
			table.remove(v2.refreshes, index)
		end
		if #v2.refreshes > 0 then
			return
		end
		v2.dispose()
		if valuesByKey[key] == v2 then
			valuesByKey[key] = nil
		end
		if #v2.waiters > 0 then
			settleWaiters(v2, refresh())
		end
	end
end

function SidebarChangeCounts.waitForMembershipRefresh(key: string, p: number, callback)
	local value = valuesByKey[key]
	if not value then
		return callback()
	end
	if p < value.changeCount then
		return value.promise
	end
	return Promise.new(function(resolve)
		table.insert(value.waiters, resolve)
	end)
end

SidebarChangeCounts.getRefreshCount = signal

function SidebarChangeCounts.markRefreshed()
	fn(signal(false) + 1)
end

function SidebarChangeCounts.missedRefresh(key: string): boolean
	local entry = dict3[key]
	return entry ~= nil and entry ~= signal(false)
end

function SidebarChangeCounts.countForLoad(key: string)
	if dict3[key] == nil then
		dict3[key] = -1
	end
	return if SduiSharedUtilities.getSduiApiStore().isInFlight(key) then nil else signal(false)
end

function SidebarChangeCounts.markLoaded(key: string, p: number?)
	if p ~= nil then
		dict3[key] = p
	end
end
function SidebarChangeCounts.resetForTests()
	for _, value in valuesByKey do
		value.dispose()
	end
	table.clear(valuesByKey)
	table.clear(dict)
	table.clear(dict2)
	table.clear(dict3)
	fn(0)
end

return SidebarChangeCounts