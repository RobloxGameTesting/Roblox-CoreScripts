-- 3 of 3 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local ReactDebugCurrentFrame = {}

local currentExtraStackFrame

function ReactDebugCurrentFrame.setExtraStackFrame(stack: string?)
	if ReactGlobals.__DEV__ then
		currentExtraStackFrame = stack
	end
end

if ReactGlobals.__DEV__ then
	ReactDebugCurrentFrame.getCurrentStack = nil

	function ReactDebugCurrentFrame.getStackAddendum()
		local stack = ""

		if currentExtraStackFrame then
			stack ..= currentExtraStackFrame
		end

		local impl = ReactDebugCurrentFrame.getCurrentStack
		if impl then
			stack ..= impl() or ""
		end

		return stack
	end
end

return ReactDebugCurrentFrame