local _, result = xpcall(function()
	return game:DefineFastFlag("SignalsSchedulerResetStateAfterErrors", false)
end, function()
	return true
end)

local _, result2 = xpcall(function()
	return game:DefineFastFlag("SignalsEffectCleanup", false)
end, function()
	return true
end)

local _, result3 = xpcall(function()
	return game:DefineFastFlag("SignalsCompactSignal", false)
end, function()
	return true
end)

local _, result4 = xpcall(function()
	return game:DefineFastFlag("SignalsCompactComputed", false)
end, function()
	return true
end)

local _, result5 = xpcall(function()
	return game:DefineFastFlag("SignalsCompactEffect", false)
end, function()
	return true
end)

return {
	SignalsSchedulerResetStateAfterErrors = result,
	SignalsEffectCleanup = result2,
	SignalsCompactSignal = result3,
	SignalsCompactComputed = result4,
	SignalsCompactEffect = result5,
}