# CacheTagHitMiss
[![GDS](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/gds.yaml/badge.svg)](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/gds.yaml)
[![Docs](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/docs.yaml/badge.svg)](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/docs.yaml)
[![Test](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/test.yaml/badge.svg)](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/test.yaml)
[![FPGA](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/fpga.yaml/badge.svg)](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/actions/workflows/fpga.yaml)


# Cache Tag Hit/Miss Controller

**Tiny Tapeout submission, SkyWater 130nm, TTSKY26e**

- [Read the full project documentation](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/blob/main/docs/info.md)
- [Project information](https://github.com/pavansaradhyaec23-ae/CacheTagHitMiss/blob/main/info.yaml)

## What is this?

This project implements a **4-entry direct-mapped Cache Tag Hit/Miss Controller** in digital logic.

It receives an 8-bit address and checks whether the requested cache entry contains a valid tag matching the requested address.

The controller uses tag comparison and valid-bit tracking to determine whether an access is a cache hit or miss. It also maintains hit and access counters to monitor cache activity and calculate the cache hit rate.

The design provides a compact hardware implementation of cache tag management suitable for ASIC implementation through the Tiny Tapeout flow.

## Design summary

- **Top module:** `tt_um_pavansaradhyaec23_cachetaghitmiss`
- **Technology:** SkyWater 130nm (SKY130A)
- **Language:** Verilog
- **Address width:** 8 bits
- **Cache entries:** 4
- **Cache organization:** Direct-mapped
- **Tag width:** 6 bits
- **Index width:** 2 bits
- **Clock:** 10 MHz
- **Tile size:** 1×1
- **Tiny Tapeout flow:** SKY26e
- **Physical verification:** GDS generation, precheck, gate-level test and viewer completed successfully

## How it works

The controller receives an 8-bit address and divides it into two fields:

- `ADDR[7:2]` represents the 6-bit tag.
- `ADDR[1:0]` represents the 2-bit index.

The index selects one of the four cache entries. The selected entry's valid bit is checked, and its stored tag is compared with the requested tag.

The controller determines the result:

- If the entry is valid and the tags match, the access is a **hit**.
- If the entry is invalid or the tags do not match, the access is a **miss**.
- On a miss, the selected entry's tag is updated and its valid bit is set.
- The hit counter increments on a hit.
- The access counter increments for every access request.

The `HIT` and `MISS` outputs indicate the access result.

The `COUNT_SELECT` input selects which counter is displayed through the output pins:

- `0` selects the hit counter.
- `1` selects the access counter.

The lower 6 bits of the selected counter are available at the output.

The hit rate can be calculated as:

**Hit Rate = (Hit Count / Access Count) × 100%**

## Verification

The design was verified using Icarus Verilog and Cocotb.

The testbench checks:

- Reset behavior
- First-access miss
- Repeated-access hit
- Same-index, different-tag miss
- Correct hit and access counter updates

The Tiny Tapeout workflow successfully completed GDS generation, precheck, gate-level simulation, and viewer deployment.

## About

This project was executed by Pavan S Aradhya, Somashekhar S Biradar, Y S Harshal, Sujal P Koligudd, and Shylashree N from RVCE.

We sincerely acknowledge the Centre of Excellence in Integrated Circuits and Systems (CoE-ICAS) and the Department of Electronics and Communication Engineering (ECE), RVCE, for providing the necessary resources.

Our special gratitude goes to Dr. H V Ravish Aradhya (HoD, ECE), Dr. K R Usha Rani (Associate Dean), Dr. K S Geetha (Vice Principal), and Dr. K N Subramanya (Principal) for their encouragement, guidance, and support.
