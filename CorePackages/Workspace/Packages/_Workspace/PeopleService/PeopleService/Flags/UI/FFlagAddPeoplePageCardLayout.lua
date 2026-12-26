game:DefineFastFlag("AddPeoplePageCardLayout4", false)

local addPeoplePageLayoutSettings = game:GetEngineFeature("AddPeoplePageLayoutSettings")

return function()
	return game:GetFastFlag("AddPeoplePageCardLayout4") and addPeoplePageLayoutSettings
end