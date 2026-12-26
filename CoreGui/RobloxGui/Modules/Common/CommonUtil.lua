local CommonUtil = {}

function CommonUtil.TableConcat(self, list)
	for i = 1, #list do
		self[#self + 1] = list[i]
	end
	return self
end

function CommonUtil.SortByName(list)
	local function compareInstanceNames(a, b): boolean
		return a.Name < b.Name
	end
	table.sort(list, compareInstanceNames)
	return list
end

return CommonUtil