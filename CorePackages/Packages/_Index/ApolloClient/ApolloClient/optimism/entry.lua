-- 25 of 25 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Set = LuauPolyfill.Set
local Map = LuauPolyfill.Map
local Error = LuauPolyfill.Error

local exports = {}

local NONE = newproxy(true)
getmetatable(NONE).__tostring = function(): string
	return "Value.None"
end

local rememberParent
local reallyRecompute
local recomputeNewValue
local mightBeDirty
local setClean
local reportDirty
local reportClean
local eachParent
local reportDirtyChild
local reportCleanChild
local removeDirtyChild
local forgetChildren
local forgetChild
local maybeSubscribe

local parentEntrySlot = require(script.Parent.context).parentEntrySlot
local initTypesModule = require(script.Parent.initTypes)

local depTypesModule = require(script.Parent.depTypes)

local helpersModule = require(script.Parent.helpers)
local maybeUnsubscribe = helpersModule.maybeUnsubscribe
local toArray = helpersModule.toArray

local emptySetPool = {}

local function assert(condition, optionalMessage: string?) -- 6 equivalent calls inferred from this helper
	if not condition then
		error(Error.new(optionalMessage or "assertion failure"))
	end
end

local entryTypesModule = require(script.Parent.entryTypes)
local anyEntryTypesModule = require(script.Parent.anyEntryTypes)

local function valueIs(a, b) -- 1 equivalent call inferred from this helper
	local len = #a
	local flag = false

	if len > 0 then
		flag = len == #b and a[len] == b[len]
	end

	return flag
end

local function valueGet(value)
	if value[2] ~= nil then
		error(value[2])
	elseif value[1] ~= nil then
		if value[1] == NONE then
			return nil
		end
		return value[1]
	else
		error(Error.new("unknown value"))
	end
end

local function valueCopy(value) -- 1 equivalent call inferred from this helper
	return table.clone(value)
end

local Entry = {}
Entry.__index = Entry
Entry.count = 0

function Entry.new(fn)
	local self = setmetatable({}, Entry)

	self.parents = Set.new()

	self.childValues = Map.new(nil)

	self.dirtyChildren = nil
	self.dirty = true
	self.recomputing = false
	self.value = {}

	self.deps = nil

	self.fn = fn

	Entry.count += 1

	return self
end

function Entry:peek()
	if #self.value == 1 and not mightBeDirty(self) then
		rememberParent(self)
		return self.value[1]
	end
	return nil
end

function Entry:recompute(args)
	assert(not self.recomputing, "already recomputing") -- inferred equivalent call
	rememberParent(self)
	if mightBeDirty(self) then
		return reallyRecompute(self, args)
	end
	return valueGet(self.value)
end

function Entry:setDirty()
	if self.dirty then
		return
	end
	self.dirty = true

	self.value = {}

	reportDirty(self)

	maybeUnsubscribe(self)
end

function Entry:dispose()
	self:setDirty()

	forgetChildren(self)

	eachParent(self, function(parent, child)
		parent:setDirty()
		forgetChild(parent, self)
		return nil
	end)
end

function Entry:forget()
	self:dispose()
end

function Entry:dependOn(dep)
	dep:add(self)
	if not self.deps then
		local ref = table.remove(emptySetPool)
		self.deps = ref or Set.new()
	end

	self.deps:add(dep)
end

function Entry:forgetDeps()
	if self.deps then
		Array.forEach(toArray(self.deps), function(object)
			object:delete(self)
		end)
		self.deps:clear()
		table.insert(emptySetPool, self.deps)
		self.deps = nil
	end
end

exports.Entry = Entry

function rememberParent(child)
	local parent = parentEntrySlot:getValue()

	if parent then
		child.parents:add(parent)

		if not parent.childValues:has(child) then
			parent.childValues:set(child, {})
		end

		if mightBeDirty(child) then
			reportDirtyChild(parent, child)
		else
			reportCleanChild(parent, child)
		end

		return parent
	end
	return nil
end

function reallyRecompute(entry, args)
	forgetChildren(entry)

	parentEntrySlot:withValue(entry, recomputeNewValue, { entry, args })

	if maybeSubscribe(entry, args) then
		setClean(entry)
	end

	return valueGet(entry.value)
end

function recomputeNewValue(_self, entry, args)
	entry.recomputing = true

	table.clear(entry.value)

	local ok, result = pcall(entry.fn, table.unpack(args))
	if ok then
		entry.value[1] = result

		if entry.value[1] == nil then
			entry.value[1] = NONE
		end
	end
	if not ok then
		entry.value[2] = result
	end

	entry.recomputing = false
end

function mightBeDirty(entry)
	return entry.dirty or entry.dirtyChildren ~= nil and entry.dirtyChildren.size > 0
end

function setClean(entry)
	entry.dirty = false

	if mightBeDirty(entry) then
		return
	end

	reportClean(entry)
end

function reportDirty(child)
	eachParent(child, reportDirtyChild)
end

function reportClean(child)
	eachParent(child, reportCleanChild)
end

function eachParent(child, callback)
	local parentCount = child.parents.size

	if parentCount then
		local parents = toArray(child.parents)
		for i = 1, parentCount do
			callback(parents[i], child)
		end
	end
end

function reportDirtyChild(parent, child)
	if _G.__DEV__ then
		assert(parent.childValues:has(child)) -- inferred equivalent call
		assert(mightBeDirty(child)) -- inferred equivalent call
	end

	local parentWasClean = not mightBeDirty(parent)

	if not parent.dirtyChildren then
		local ref = table.remove(emptySetPool)
		parent.dirtyChildren = ref or Set.new()
	elseif parent.dirtyChildren:has(child) then
		return
	end

	parent.dirtyChildren:add(child)

	if parentWasClean then
		reportDirty(parent)
	end
end

function reportCleanChild(parent, child)
	if _G.__DEV__ then
		assert(parent.childValues:has(child)) -- inferred equivalent call
		assert(not mightBeDirty(child)) -- inferred equivalent call
	end

	local childValue = parent.childValues:get(child)
	if #childValue == 0 then
		parent.childValues:set(child, valueCopy(child.value)) -- inferred equivalent call
	elseif not valueIs(childValue, child.value) then -- inferred equivalent call
		parent:setDirty()
	end

	removeDirtyChild(parent, child)

	if mightBeDirty(parent) then
		return
	end

	reportClean(parent)
end

function removeDirtyChild(parent, child)
	local dc = parent.dirtyChildren
	if dc ~= nil then
		dc:delete(child)
		if dc.size == 0 then
			if #emptySetPool < 100 then
				table.insert(emptySetPool, dc)
			end
			parent.dirtyChildren = nil
		end
	end
end

function forgetChildren(parent)
	if parent.childValues.size > 0 then
		local children = table.clone(parent.childValues:keys())
		Array.forEach(children, function(child)
			forgetChild(parent, child)
		end)
	end

	parent:forgetDeps()

	assert(parent.dirtyChildren == nil) -- inferred equivalent call
end

function forgetChild(parent, child)
	child.parents:delete(parent)
	parent.childValues:delete(child)
	removeDirtyChild(parent, child)
end

function maybeSubscribe(entry, args): boolean
	if typeof(entry.subscribe) == "function" and not pcall(function(): (nil, boolean)
		maybeUnsubscribe(entry)
		entry.unsubscribe = entry.subscribe(table.unpack(args))
		return nil, false
	end) then
		entry:setDirty()
		return false
	end

	return true
end

return exports