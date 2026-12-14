class_name Date
extends Resource


@export_range(1, 31) var day: int = 1
@export_range(1, 12) var month: int = 1
@export var year: int = 2000


func _init(new_day: int = 1, new_month: int = 1, new_year: int = 2000) -> void:
	day = new_day
	month = new_month
	year = new_year


static func format_or_blank(date: Date) -> String:
	return date.format() if date else ""


func format() -> String:
	return "%02d.%02d.%d" % [day, month, year]


## Returns -1 if this date is before [param other], 1 if after, 0 if the same.
func compare_to(other: Date) -> int:
	if year != other.year:
		return signi(year - other.year)
	if month != other.month:
		return signi(month - other.month)
	return signi(day - other.day)


func is_before(other: Date) -> bool:
	return compare_to(other) < 0


func is_after(other: Date) -> bool:
	return compare_to(other) > 0


func is_same_as(other: Date) -> bool:
	return compare_to(other) == 0
