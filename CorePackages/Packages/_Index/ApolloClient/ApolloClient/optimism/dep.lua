-- 4 of 4 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local Set = LuauPolyfill.Set
local Array = LuauPolyfill.Array

local exports = {}

local anyEntryTypesModule = require(script.Parent.anyEntryTypes)

local initTypesModule = require(script.Parent.initTypes)

local parentEntrySlot = require(script.Parent.context).parentEntrySlot
local helpersModule = require(script.Parent.helpers)
local hasOwnProperty = helpersModule.hasOwnProperty

local maybeUnsubscribe = helpersModule.maybeUnsubscribe
local toArray = helpersModule.toArray

local EntryMethods = {
	setDirty = true,
	dispose = true,
	forget = true,
}

local depTypesModule = require(script.Parent.depTypes)

function exports.dep(options)
	local depsByKey = {}

	local subscribe = if options ~= nil then options.subscribe else options

	local depend = setmetatable({}, {
		__call = function(_self, key)
			local parent = parentEntrySlot:getValue()
			if parent ~= nil then
				local dep = depsByKey[key]

				if not dep then
					dep = Set.new()

					depsByKey[key] = dep
				end

				parent:dependOn(dep)

				if type(subscribe) == "function" then
					maybeUnsubscribe(dep)

					dep.unsubscribe = subscribe(key)
				end
			end
		end,
	})

	function depend.dirty(_self, key, entryMethodName: string?)
		local dep = depsByKey[key]

		if dep then
			local entryMethodName2 = if entryMethodName and hasOwnProperty(EntryMethods, entryMethodName)
				then entryMethodName
				else "setDirty"

			Array.forEach(toArray(dep), function(item)
				item[entryMethodName2](item)
			end)

			depsByKey[key] = nil

			maybeUnsubscribe(dep)
		end
	end

	return depend
end

return exports