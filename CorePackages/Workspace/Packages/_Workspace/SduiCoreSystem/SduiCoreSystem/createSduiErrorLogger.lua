local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)

local function createSduiErrorLogger(p, p2, p3: string?)
	local clone = table.clone(p)

	local __sduiReportError = clone.__sduiReportError or p.reportError
	local sduiErrorContext = p2 or clone.__sduiErrorContext
	clone.__sduiReportError = __sduiReportError
	clone.__sduiErrorContext = sduiErrorContext
	function clone.reportError(p, data, p4: string, ...)
		local clone = table.clone(data)

		if not data.fullName and not data.rctPath and not data.templateId and sduiErrorContext then
			addSduiErrorContextFields(clone, sduiErrorContext)
		end
		clone.name = clone.name or p3
		__sduiReportError(p, clone, p4, ...)
	end
	return clone
end

return createSduiErrorLogger