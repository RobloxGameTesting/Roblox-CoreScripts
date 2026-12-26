return function(p)
	if p and p.InviteUser ~= 0 then
		return p.InviteUser
	end

	return nil
end