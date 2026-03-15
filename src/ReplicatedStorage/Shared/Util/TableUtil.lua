local TableUtil = {}

function TableUtil.DeepCopy(tbl)
	local copy = {}
	for key, value in pairs(tbl) do
		if type(value) == "table" then
			copy[key] = TableUtil.DeepCopy(value)
		else
			copy[key] = value
		end
	end
	return copy
end

return TableUtil
