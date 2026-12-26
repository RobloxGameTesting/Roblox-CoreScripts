local Package = script.Parent.Parent

local React = require(Package.React)
local Message = require(script.Parent.Message)
local MessageWriterContext = require(script.Parent.MessageWriterContext)
local useInExperienceLocalization = require(Package.ChatUIPrimitives).Hooks.useInExperienceLocalization

local function useRobloxSystemMessage()
	local messageWriter = MessageWriterContext.useMessageWriter()
	local inExperienceLocalization = useInExperienceLocalization()

	local displayRobloxSystemMessage = React.useCallback(function(p: string, p2: string)
		if not messageWriter then
			return
		end
		local kind = inExperienceLocalization(p)
		if kind == "" then
			kind = p2
		end
		if kind == "" then
			return
		end
		messageWriter.write(Message.createSystemMessage(kind, "Roblox.ChatDisabled.Info"))
	end, { messageWriter, inExperienceLocalization })

	local clearAvailabilityMessage = React.useCallback(function()
		if messageWriter then
			messageWriter.remove("Roblox.ChatDisabled.Info")
		end
	end, { messageWriter })

	local result = React.useMemo(function()
		return {
			displayRobloxSystemMessage = displayRobloxSystemMessage,
			clearAvailabilityMessage = clearAvailabilityMessage,
		}
	end, { displayRobloxSystemMessage, clearAvailabilityMessage })
	return result
end

return useRobloxSystemMessage