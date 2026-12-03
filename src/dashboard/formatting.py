def format_int(value) -> str:
    """
    Format whole-number metrics with thousands separators.

    Example:
        1697 -> 1,697
    """

    if value is None:
        return "—"

    return f"{int(value):,}"


def format_kes(value) -> str:
    """
    Format Kenyan Shilling values for executive display.

    Examples:
        9617936 -> KES 9.62M
        264142  -> KES 264K
    """

    if value is None:
        return "—"

    value = float(value)
    abs_value = abs(value)

    if abs_value >= 1_000_000_000:
        return f"KES {value / 1_000_000_000:.2f}B"

    if abs_value >= 1_000_000:
        return f"KES {value / 1_000_000:.2f}M"

    if abs_value >= 1_000:
        return f"KES {value / 1_000:.0f}K"

    return f"KES {value:,.0f}"


def format_pct(
    value,
    decimals: int = 2,
) -> str:
    """
    Format percentage-point values.

    Example:
        95.41 -> 95.41%
    """

    if value is None:
        return "—"

    return f"{float(value):.{decimals}f}%"


def format_signed_pct(
    value,
    decimals: int = 2,
) -> str:
    """
    Format percentage changes with an explicit sign.

    Examples:
        8.47   -> +8.47%
        -12.57 -> -12.57%
    """

    if value is None:
        return "—"

    return f"{float(value):+.{decimals}f}%"


def format_pp(
    value,
    decimals: int = 2,
) -> str:
    """
    Format percentage-point movements.

    Example:
        2.45 -> 2.45pp
    """

    if value is None:
        return "—"

    return f"{abs(float(value)):.{decimals}f}pp"