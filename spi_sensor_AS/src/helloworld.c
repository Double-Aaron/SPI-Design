//Header file
#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xil_io.h"
#include "sleep.h"

#define SPI_CTRL_BASE   0x43C00000
#define FPGA_REV_REG    0x00 //Hardware
#define SW_RST_REG      0x04 // software reset
#define SPI_CTRL_REG    0x08 // enable and start SPI
#define SPI_STATUS_REG  0x0C // Busy and done status
#define SPI_TX_REG      0x10 // Transmitted data
#define SPI_RX_REG      0x14 // Received data
#define SPI_CLK_DIV_REG 0x18 // SPI clock divider

#define WR(reg, val) Xil_Out32(SPI_CTRL_BASE + (reg), (val)) //Macro write
#define RD(reg) Xil_In32(SPI_CTRL_BASE + (reg))//Macro read

//Menu function
void menu()
{
    xil_printf("\r\nECE 520L - Aaron Salas\r\n");
    xil_printf("1 - Read Sensor\r\n");
    xil_printf("2 - Enable SPI\r\n");
    xil_printf("3 - Disable SPI\r\n");
    xil_printf("4 - Read All Registers\r\n");
    xil_printf("5 - Set Clock Divider\r\n");
    xil_printf("6 - Read 16 Samples\r\n");
    xil_printf("h - Help\r\n");
    xil_printf("r - Reset\r\n");
}

//SPI read functions
int spi_read()
{
    int timeout = 100000;
    RD(SPI_STATUS_REG); //Read status register
    WR(SPI_TX_REG, 0); // load transmitted data
    WR(SPI_CTRL_REG, RD(SPI_CTRL_REG) | 1);//Start SPI transaction
    while (timeout--)
    {
        if ((RD(SPI_STATUS_REG) & 3) == 2)
            return (RD(SPI_RX_REG) >> 5) & 0xFF;
    }
    xil_printf("SPI Timeout\r\n");
    return -1;
}

int main()
{
    char cmd;
    unsigned int div;
    int i, value, min, max, sum;

    init_platform();
    WR(SPI_CLK_DIV_REG, 0x18);
    menu();

    while (1)
    {
        xil_printf("\r\nEnter Command: ");
        cmd = getchar();

        if (cmd == '\r' || cmd == '\n')
            continue;

        xil_printf("%c\r\n", cmd);

        switch (cmd)
        {
        case '1':
            value = spi_read();
            if (value >= 0)
                xil_printf("Light Level: %d\r\n", value);
            break;

        case '2':
            WR(SPI_CTRL_REG, 2);
            xil_printf("SPI Enabled\r\n");
            break;

        case '3':
            WR(SPI_CTRL_REG, 0);
            xil_printf("SPI Disabled\r\n");
            break;

        case '4':
            xil_printf("FPGA_REV [00]: %08x\r\n", RD(FPGA_REV_REG));
            xil_printf("SW_RST   [04]: %08x\r\n", RD(SW_RST_REG));
            xil_printf("SPI_CTRL [08]: %08x\r\n", RD(SPI_CTRL_REG));
            xil_printf("STATUS   [0C]: %08x\r\n", RD(SPI_STATUS_REG));
            xil_printf("TX_DATA  [10]: %08x\r\n", RD(SPI_TX_REG));
            xil_printf("RX_DATA  [14]: %08x\r\n", RD(SPI_RX_REG));
            xil_printf("CLK_DIV  [18]: %08x\r\n", RD(SPI_CLK_DIV_REG));
            xil_printf("Light Level: %d\r\n",
                       (RD(SPI_RX_REG) >> 5) & 0xFF);
            break;

        case '5':
            xil_printf("Enter HEX divider (06-18): ");

            if (scanf("%x", &div) == 1 &&
                div >= 0x06 && div <= 0x18)
            {
                WR(SPI_CLK_DIV_REG, div);
                xil_printf("\r\nCLK_DIV: %x\r\n", RD(SPI_CLK_DIV_REG));
                xil_printf("SCLK: %d Hz\r\n",
                           50000000 / (2 * (RD(SPI_CLK_DIV_REG) + 1)));
                xil_printf("Write %s\r\n",
                           RD(SPI_CLK_DIV_REG) == div ? "PASS" : "FAIL");
            }
            else
                xil_printf("Invalid Divider\r\n");

            break;

        case '6':
            min = 255;
            max = 0;
            sum = 0;

            for (i = 0; i < 16; i++)
            {
                value = spi_read();
                if (value < 0) break;

                if (value < min) min = value;
                if (value > max) max = value;

                sum += value;

                xil_printf("Sample %d: %d\r\n", i + 1, value);
                usleep(100000);
            }

            if (i == 16)
                xil_printf("Min: %d Avg: %d.%02d Max: %d\r\n",
                           min, sum / 16, (sum % 16) * 100 / 16, max);
            break;

        case 'h':
            menu();
            break;

        case 'r':
            WR(SW_RST_REG, 1);
            xil_printf("Reset Complete\r\n");
            break;

        default:
            xil_printf("Invalid Command\r\n");
        }
    }

    return 0;
}
