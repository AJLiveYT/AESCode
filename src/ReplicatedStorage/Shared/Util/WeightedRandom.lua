local WeightedRandom = {}

function WeightedRandom.Roll(entries)
	local total = 0
	for _, entry in ipairs(entries) do
		total += entry.Weight
	end

	local roll = Random.new():NextNumber(0, total)
	local running = 0

	for _, entry in ipairs(entries) do
		running += entry.Weight
		if roll <= running then
			return entry
		end
	end

	return entries[#entries]
end

return WeightedRandom
