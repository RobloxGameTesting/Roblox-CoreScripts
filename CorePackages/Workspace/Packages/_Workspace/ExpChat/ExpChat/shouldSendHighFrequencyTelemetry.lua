local LocalPlayer = game:GetService("Players").LocalPlayer

return function(x): boolean
	if LocalPlayer and x > LocalPlayer.UserId % 10000 then
		return true
	end
	return false
end