# UART Protocol Specification & Frame Architecture

## 1. Protocol Fundamentals
Universal Asynchronous Receiver-Transmitter (UART) is a full-duplex, asynchronous serial communication protocol.

```
       +-------+ +----+----+----+----+----+----+----+----+ +--------+ +-------+
Line   | IDLE  | |START| D0 | D1 | D2 | D3 | D4 | D5 | D6 | D7 | | PARITY | | STOP  |
Signal | (HIGH)| |(LOW)| LSB                          MSB | |(OPT)   | |(HIGH) |
       +-------+ +----+----+----+----+----+----+----+----+ +--------+ +-------+
```

## 2. Timing Formulas
- **Bit Period**: $T_{bit} = \frac{1}{\text{Baud Rate}}$
- **Oversampling**: Receiver samples 16 times per bit period ($16\times$ clock). Center sample taken at tick 7.
- **Divisor Formula**:
  $$\text{Divisor} = \frac{f_{clk}}{16 \times \text{Baud Rate}}$$

### Divisor Values at $f_{clk} = 50\text{ MHz}$:
- **9600 Baud**: $\text{Divisor} = 325$
- **19200 Baud**: $\text{Divisor} = 163$
- **38400 Baud**: $\text{Divisor} = 81$
- **57600 Baud**: $\text{Divisor} = 54$
- **115200 Baud**: $\text{Divisor} = 27$
