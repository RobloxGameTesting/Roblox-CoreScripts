-- 7 of 8 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local Shared = require(Package.Shared)

local enableAllocationTrims = Shared.ReactFeatureFlags.enableAllocationTrims

local Binding = require(script.Parent["ReactBinding.roblox"])

local ReactCreateRef = {}

function ReactCreateRef.createRef()
	local binding = Binding.create(nil)

	local ref = {}

	if ReactGlobals.__DEV__ then
		binding._source = debug.traceback("Ref created at:", 1)
	end

	setmetatable(ref, {
		__index = function(self, key)
			if key == "current" then
				return binding:getValue()
			end
			return binding[key]
		end,

		__newindex = function(self, key, value)
			if key == "current" then
				Binding.update(binding, value)
			end

			binding[key] = value
		end,
		__tostring = function(self): string
			return string.format("Ref(%s)", tostring(binding:getValue()))
		end,
	})

	return ref
end

local function refNewIndex(self, key: string, value)
	local binding = getmetatable(self).__index
	binding[key] = value
	if key == "current" then
		Binding.update(binding, value)
	end
end

local function refToString(self): string
	return string.format("Ref(%s)", tostring(getmetatable(self).__index:getValue()))
end

local function createRefWithoutClosures()
	local source
	if ReactGlobals.__DEV__ then
		source = debug.traceback("Ref created at:", 1)
	end

	local binding = Binding.createWithoutUpdater(nil, source)

	return setmetatable({}, {
		__index = binding,
		__newindex = refNewIndex,
		__tostring = refToString,
	})
end

if enableAllocationTrims then
	ReactCreateRef.createRef = createRefWithoutClosures
end

return ReactCreateRef