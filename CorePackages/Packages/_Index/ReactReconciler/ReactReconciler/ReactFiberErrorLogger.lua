-- 2 of 3 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)

local inspect = LuauPolyfill.util.inspect
local setTimeout = LuauPolyfill.setTimeout

local Shared = require(Package.Shared)
local console = Shared.console
local errorToString = Shared.errorToString

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactCapturedValue = require(script.Parent.ReactCapturedValue)

local showErrorDialog = require(script.Parent.ReactFiberErrorDialog).showErrorDialog
local ClassComponent = require(script.Parent.ReactWorkTags).ClassComponent
local getComponentName = require(Package.Shared).getComponentName

local ReactFiberErrorLogger = {}

function ReactFiberErrorLogger.logCapturedError(boundary, errorInfo)
	local ok, result = pcall(function()
		local logError = showErrorDialog(boundary, errorInfo)

		if logError == false then
			return nil
		end

		local error_ = errorInfo.value
		if ReactGlobals.__DEV__ then
			local source = errorInfo.source
			local stack = errorInfo.stack
			local componentStack = stack or ""

			if error_ ~= nil and error_._suppressLogging then
				if boundary.tag == ClassComponent then
					return
				end

				console.error(error_)
			end

			local componentName = if source ~= nil then getComponentName(source.type) else nil

			local componentNameMessage
			if componentName then
				componentNameMessage = "The above error occurred in the <" .. tostring(componentName) .. "> component:"
			else
				componentNameMessage = "The above error occurred in one of your React components:"
			end

			local errorBoundaryName = getComponentName(boundary.type)

			local errorBoundaryMessage
			if errorBoundaryName then
				errorBoundaryMessage = "React will try to recreate this component tree from scratch "
					.. "using the error boundary you provided, " .. errorBoundaryName .. "."
			else
				errorBoundaryMessage = "Consider adding an error boundary to your tree to customize error handling behavior.\nVisit https://reactjs.org/link/error-boundaries to learn more about error boundaries."
			end

			local combinedMessage = componentNameMessage .. "\n" .. componentStack .. "\n\n" .. errorBoundaryMessage

			console.error(combinedMessage)
		else
			console.error(inspect(error_))
		end

		return nil
	end)

	if not ok then
		warn("failed to error with error: " .. inspect(result))

		setTimeout(function()
			error(errorToString(result))
		end)
	end
end

return ReactFiberErrorLogger