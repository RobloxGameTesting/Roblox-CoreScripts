local function isSuccess(p: number): boolean
	if p == 304 then
		return true
	end
	return p >= 200 and p < 300
end

return { isSuccess = isSuccess }