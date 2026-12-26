local SduiErrors = require(script.Parent.SduiErrors)

local function addSduiErrorContextFields(state, data)
	if data then
		state.fullName = data.fullName
		state.rctPath = data.rctPath
		state.templateId = data.templateId
	end
end

return addSduiErrorContextFields