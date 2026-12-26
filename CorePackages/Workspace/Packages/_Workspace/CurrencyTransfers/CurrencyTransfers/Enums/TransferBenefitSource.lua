local TransferBenefitSource = {
	Free = "Free",
	RobloxSubscription = "RobloxSubscription",
}

local list = {
	TransferBenefitSource.RobloxSubscription,
	TransferBenefitSource.Free,
}

local dict = {
	robloxsubscription = TransferBenefitSource.RobloxSubscription,
	free = TransferBenefitSource.Free,
}

function TransferBenefitSource.fromValue(value)
	if type(value) == "number" then
		return list[value]
	elseif type(value) == "string" then
		return dict[string.lower(value)]
	end
	return nil
end

return TransferBenefitSource