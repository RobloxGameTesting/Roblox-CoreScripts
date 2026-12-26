local function fn(data): boolean -- 3 equivalent calls inferred from this helper
	return data.order ~= nil and not data.moderated and not data.failed
end

return function(data, data2)
	if data.order and data2.order then
		return data.order < data2.order
	elseif fn(data) or fn(data2) then -- inferred equivalent call
		return fn(data2) -- inferred equivalent call
	end

	local unixTimestamp = data.sent and data.sent:GetUnixTimestamp()
	local sentUnixTimestamp = data2.sent and data2.sent:GetUnixTimestamp()
	if unixTimestamp and sentUnixTimestamp and unixTimestamp ~= sentUnixTimestamp then
		return unixTimestamp < sentUnixTimestamp
	elseif data.id and data2.id and data.id ~= data2.id then
		return data.id > data2.id
	end
	return data2.moderated == true or data2.failed == true
end