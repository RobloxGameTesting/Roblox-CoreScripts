local parent = script.Parent.Parent
local parent2 = parent.Parent
local Logging = require(parent2.AppCommonLib).Logging
local checkAndSendEvent = require(parent.Utils.checkAndSendEvent)

return function(
	p: string,
	state: string?,
	is_alt_attempt: boolean?,
	origin: string?,
	field: string?,
	associatedText: string?
)
	local v = {}

	if state then
		if type(state) ~= "string" then
			Logging.warn("Failure logging authPageLoad: Expected state to be a string but got " .. type(state))
			return
		end

		v.state = state
	end

	if is_alt_attempt ~= nil then
		if type(is_alt_attempt) ~= "boolean" then
			Logging.warn(
				"Failure logging authPageLoad: Expected isAltAttempt to be a boolean but got " .. type(is_alt_attempt)
			)
			return
		end

		v.is_alt_attempt = is_alt_attempt
	end

	if origin then
		if type(origin) ~= "string" then
			Logging.warn("Failure logging authPageLoad: Expected origin to be a string but got " .. type(origin))
			return
		end

		v.origin = origin
	end

	if field ~= nil then
		if type(field) ~= "string" then
			Logging.warn("Failure logging authPageLoad: Expected field to be a string but got " .. type(field))
		end

		v.field = tostring(field)
	end

	if associatedText ~= nil then
		if type(associatedText) ~= "string" then
			Logging.warn(
				"Failure logging authPageLoad: Expected associatedText to be a string but got " .. type(associatedText)
			)
		end

		v.associatedText = tostring(associatedText)
	end

	checkAndSendEvent(p, "authPageload", v)
end