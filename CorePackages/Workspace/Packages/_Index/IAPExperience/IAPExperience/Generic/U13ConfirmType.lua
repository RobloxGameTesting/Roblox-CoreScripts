local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local addRawValueMethodToEnum = require(parent2.Utility.addRawValueMethodToEnum)
local enumerate = require(parent3.enumerate)

local options = {
	None = "None",
	U13PaymentModal = "U13PaymentModal",
	U13MonthlyThreshold1Modal = "U13MonthlyThreshold1Modal",
	U13MonthlyThreshold2Modal = "U13MonthlyThreshold2Modal",
	ParentalConsentWarningPaymentModal13To17 = "ParentalConsentWarningPaymentModal13To17",
}

local result = enumerate(script.Name, options)

addRawValueMethodToEnum(result, options)

return result