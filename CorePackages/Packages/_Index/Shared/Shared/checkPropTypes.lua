-- 3 of 4 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Error = LuauPolyfill.Error

local console = require(script.Parent.console)

local loggedTypeFailures = {}

local ReactComponentStackFrame = require(script.Parent.ReactComponentStackFrame)

local describeUnknownElementTypeFrameInDEV = ReactComponentStackFrame.describeUnknownElementTypeFrameInDEV

local ReactSharedInternals = require(script.Parent.ReactSharedInternals)

local describeError = require(script.Parent["ErrorHandling.roblox"]).describeError

local ReactDebugCurrentFrame = ReactSharedInternals.ReactDebugCurrentFrame

local function setCurrentlyValidatingElement(element) -- 4 equivalent calls inferred from this helper
	if ReactGlobals.__DEV__ then
		if element then
			local owner = element._owner
			local stack = describeUnknownElementTypeFrameInDEV(
				element.type,
				element._source,
				if owner ~= nil then owner.type else nil
			)

			ReactDebugCurrentFrame.setExtraStackFrame(stack)
		else
			ReactDebugCurrentFrame.setExtraStackFrame(nil)
		end
	end
end

local function checkPropTypes(propTypes, validateProps, props, location: string, componentName: string?, element)
	if ReactGlobals.__DEV__ or ReactGlobals.__DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		if propTypes and validateProps then
			console.warn(
				"You've defined both propTypes and validateProps on " .. (componentName or "a component")
			)
		end

		if validateProps then
			if typeof(validateProps) ~= "function" then
				console.error(
					("validateProps must be a function, but it is a %s.\nCheck the definition of the component %q."):format(
						typeof(validateProps),
						componentName or ""
					)
				)
			else
				local success, failureReason = validateProps(props)

				if not success then
					failureReason = failureReason or "<Validator function did not supply a message>"

					local message = string.format(
						"validateProps failed on a %s type in %s: %s",
						location,
						componentName or "<UNKNOWN Component>",
						tostring(failureReason)
					)

					error(message)
				end
			end
		end

		if propTypes then
			assert(typeof(propTypes) == "table", "propTypes needs to be a table")

			for typeSpecName, _ in propTypes do
				local _, result = xpcall(function()
					if typeof(propTypes[typeSpecName]) ~= "function" then
						local err = Error.new(
							(componentName or "React class") .. ": " .. location .. " type `" .. typeSpecName
								.. "` is invalid; "
								.. "it must be a function, usually from the `prop-types` package, but received `"
								.. typeof(propTypes[typeSpecName]) .. "`."
								.. "This often happens because of typos such as `PropTypes.function` instead of `PropTypes.func`."
						)
						err.name = "Invariant Violation"
						error(err)
					end

					return propTypes[typeSpecName](
						props,
						typeSpecName,
						componentName,
						location,
						nil,
						"SECRET_DO_NOT_PASS_THIS_OR_YOU_WILL_BE_FIRED"
					)
				end, describeError)

				local isErrorObject = typeof(result) == "table"
				if result ~= nil and not isErrorObject then
					setCurrentlyValidatingElement(element) -- inferred equivalent call
					console.error(string.format(
						"%s: type specification of %s `%s` is invalid; the type checker function must return `nil` or an `Error` but returned a %s. You may have forgotten to pass an argument to the type checker creator (arrayOf, instanceOf, objectOf, oneOf, oneOfType, and shape all require an argument).",
						componentName or "React class",
						location,
						typeSpecName,
						typeof(result)
					))
					setCurrentlyValidatingElement() -- inferred equivalent call
				end

				if not isErrorObject or loggedTypeFailures[result.message] ~= nil then
					continue
				end

				loggedTypeFailures[tostring(result.message)] = true
				setCurrentlyValidatingElement(element) -- inferred equivalent call
				console.warn(
					string.format(
						"Failed %s type: %s",
						location,
						tostring(result.message)
					)
				)
				setCurrentlyValidatingElement() -- inferred equivalent call
			end
		end
	end
end

return checkPropTypes