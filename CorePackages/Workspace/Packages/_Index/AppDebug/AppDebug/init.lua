local function fn() end

local DevOnly = script:FindFirstChild("DevOnly")

local debounce = false
local fn2

local function register()
	if _G.ENVIRONMENT == "PRODUCTION" or DevOnly == nil then
		return fn
	end

	if debounce then
		return fn2 or fn
	end
	debounce = true

	local list = { require(DevOnly.TagAnnotation.TagAnnotationSection) }

	fn2 = function()
		for _, item in list do
			item()
		end
		debounce = false
		fn2 = nil
	end

	return fn2
end

return {
	["jest.config"] = script["jest.config"],
	dumpInstanceTree = require(script.dumpInstanceTree),
	idFor = require(script.idFor),
	littleTraceback = require(script.littleTraceback),
	logTreeGraphviz = require(script.logTreeGraphviz),
	LogTree = require(script.LogTree),
	register = register,
}