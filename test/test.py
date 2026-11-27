
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


async def access_cache(dut, address, access=1):
    """Apply an address and access request, then sample outputs."""
    dut.ui_in.value = address
    dut.uio_in.value = access  # bit 0 = access, bit 1 = counter select

    # Allow combinational hit/miss outputs to settle.
    await Timer(1, unit="ns")

    hit = int(dut.uo_out.value) & 0x01
    miss = (int(dut.uo_out.value) >> 1) & 0x01

    # Cache updates on the next rising clock edge.
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    return hit, miss


async def read_counter(dut, address, select_access_count):
    """Read the lower 6 bits of a counter."""
    dut.ui_in.value = address
    dut.uio_in.value = 0x02 if select_access_count else 0x00
    await Timer(1, unit="ns")

    output_value = int(dut.uo_out.value)
    return (output_value >> 2) & 0x3F


@cocotb.test()
async def test_cache_tag_hit_miss(dut):
    dut._log.info("Starting cache tag controller test")

    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Reset
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await Timer(20, unit="ns")
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    # Reset should clear both counters.
    assert await read_counter(dut, 0, False) == 0
    assert await read_counter(dut, 0, True) == 0
    dut._log.info("PASS: reset clears counters")

    # First access to address 0x10 should miss.
    hit, miss = await access_cache(dut, 0x10)
    assert hit == 0 and miss == 1
    dut._log.info("PASS: first access is a miss")

    # Repeated access to same address should hit.
    hit, miss = await access_cache(dut, 0x10)
    assert hit == 1 and miss == 0
    dut._log.info("PASS: repeated access is a hit")

    # Address 0x14 has same index as 0x10, but a different tag.
    # It should replace the previous tag and miss.
    hit, miss = await access_cache(dut, 0x14)
    assert hit == 0 and miss == 1
    dut._log.info("PASS: same-index different-tag access misses")

    # 3 accesses total; 1 hit.
    assert await read_counter(dut, 0, False) == 1
    assert await read_counter(dut, 0, True) == 3
    dut._log.info("PASS: hit count = 1, access count = 3")

    # Access 0x14 again: now it should hit.
    hit, miss = await access_cache(dut, 0x14)
    assert hit == 1 and miss == 0

    assert await read_counter(dut, 0, False) == 2
    assert await read_counter(dut, 0, True) == 4
    dut._log.info("PASS: final hit count = 2, access count = 4")

    dut._log.info("ALL CACHE TESTS PASSED")

