-- 4 of 4 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Shared = script.Parent
local Packages = Shared.Parent
local ReactGlobals = require(Packages.ReactGlobals)
local LuauPolyfill = require(Packages.LuauPolyfill)
local Error = LuauPolyfill.Error
local inspect = LuauPolyfill.util.inspect
local getComponentName = require(script.Parent.getComponentName)

local __DEV__ = ReactGlobals.__DEV__
local SafeFlags = require(Packages.SafeFlags)

local GetFFlagReactInstanceMapDisableErrorChecking = SafeFlags.createGetFFlag("ReactInstanceMapDisableErrorChecking")

local FFlagReactInstanceMapDisableErrorChecking = GetFFlagReactInstanceMapDisableErrorChecking()

local exports = {}

local function isValidFiber(fiber): boolean -- 4 equivalent calls inferred from this helper
	return fiber.tag ~= nil and fiber.subtreeFlags ~= nil and fiber.lanes ~= nil and fiber.childLanes ~= nil
end

function exports.remove(self)
	self._reactInternals = nil
end

if not FFlagReactInstanceMapDisableErrorChecking or __DEV__ then
	function exports.get(key)
		local value = key._reactInternals
		if not isValidFiber(value) then -- inferred equivalent call
			error(
				Error.new(
					"invalid fiber in " .. (getComponentName(key) or "UNNAMED Component")
						.. " during get from ReactInstanceMap! " .. inspect(value)
				)
			)
		elseif value.alternate ~= nil and not isValidFiber(value.alternate) then -- inferred equivalent call
			error(
				Error.new(
					"invalid alternate fiber (" .. (getComponentName(key) or "UNNAMED alternate") .. ") in "
						.. (getComponentName(key) or "UNNAMED Component") .. " during get from ReactInstanceMap! "
						.. inspect(value.alternate)
				)
			)
		end
		return value
	end
else
	function exports.get(self)
		return self._reactInternals
	end
end

function exports.has(self): boolean
	return self._reactInternals ~= nil
end

if not FFlagReactInstanceMapDisableErrorChecking or __DEV__ then
	function exports.set(key, value)
		local parent = value

		while parent ~= nil do
			if not isValidFiber(parent) then -- inferred equivalent call
				local message = "invalid fiber in " .. (getComponentName(key) or "UNNAMED Component")
					.. " being set in ReactInstanceMap! " .. inspect(parent) .. "\n"

				if value ~= parent then
					message ..= " (from original fiber " .. (getComponentName(key) or "UNNAMED Component") .. ")"
				end
				error(Error.new(message))
			elseif parent.alternate ~= nil and not isValidFiber(parent.alternate) then -- inferred equivalent call
				local message = "invalid alternate fiber (" .. (getComponentName(key) or "UNNAMED alternate")
					.. ") in " .. (getComponentName(key) or "UNNAMED Component") .. " being set in ReactInstanceMap! "
					.. inspect(parent.alternate) .. "\n"

				if value ~= parent then
					message ..= " (from original fiber " .. (getComponentName(key) or "UNNAMED Component") .. ")"
				end
				error(Error.new(message))
			end
			parent = parent.return_
		end
		key._reactInternals = value
	end
else
	function exports.set(self, reactInternals)
		self._reactInternals = reactInternals
	end
end

return exports