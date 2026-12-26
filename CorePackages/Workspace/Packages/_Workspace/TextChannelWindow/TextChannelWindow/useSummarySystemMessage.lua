local Package = script.Parent.Parent

local React = require(Package.React)
local Signals = require(Package.Signals)
local Foundation = require(Package.Foundation)
local ChatUIPrimitives = require(Package.ChatUIPrimitives)
local Message = require(script.Parent.Message)
local MessageWriterContext = require(script.Parent.MessageWriterContext)

local useInExperienceLocalization = ChatUIPrimitives.Hooks.useInExperienceLocalization

local object = setmetatable({}, { __mode = "k" })

local function useSummarySystemMessage(p, callback)
	local messageWriter = MessageWriterContext.useMessageWriter()
	local inExperienceLocalization = useInExperienceLocalization()

	React.useEffect(function()
		if not messageWriter or p == nil then
			return
		end
		local v = p
		if v.Name ~= "RBXGeneral" then
			return
		end

		local effect = Signals.createEffect(function(p)
			if not callback(p) or object[v] then
				return
			end
			local result = inExperienceLocalization("CoreScripts.TextChat.ChatWindow.SummarySystemMessage")
			if result == "" then
				result = "Roblox auto-generates summaries of players' messages."
			end
			object[v] = true
			messageWriter.write(
				Message.createExperienceSystemMessage(
					result,
					"Roblox.Summary.Info:" .. v.Name,
					Foundation.Enums.IconName.Nebula
				)
			)
		end)
		return effect
	end, { messageWriter, inExperienceLocalization, p, callback })
end

return useSummarySystemMessage