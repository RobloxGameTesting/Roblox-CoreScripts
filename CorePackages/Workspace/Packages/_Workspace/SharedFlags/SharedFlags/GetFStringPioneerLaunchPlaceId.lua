game:DefineFastString("PioneerLaunchPlaceId", "")

return function(): number?
	local pioneerLaunchPlaceId = tonumber(game:GetFastString("PioneerLaunchPlaceId"))
	if not pioneerLaunchPlaceId or pioneerLaunchPlaceId <= 0 then
		return nil
	end

	return pioneerLaunchPlaceId
end