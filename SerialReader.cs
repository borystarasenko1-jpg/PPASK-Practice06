using System;
using System.Globalization;
using System.IO.Ports;

// Концептуальний приклад (варіант 2): ПЛК -> COM-порт -> .NET-програма.
// Рядок виду LEVEL=75.5;PRESSURE=2.4
class Program
{
    static void Main()
    {
        using var port = new SerialPort("COM3", 9600, Parity.None, 8, StopBits.One);
        port.NewLine = "\r\n";
        port.Open();

        string response = port.ReadLine();          // LEVEL=75.5;PRESSURE=2.4
        (double level, double pressure) = Parse(response);

        Console.WriteLine($"Рівень = {level} %, тиск = {pressure} бар");
    }

    // Розбір винесено в окремий метод, щоб його можна було перевірити без порту
    public static (double Level, double Pressure) Parse(string line)
    {
        string[] parts = line.Trim().Split(';');
        // InvariantCulture: у повідомленні крапка, а не кома
        double level = double.Parse(parts[0].Replace("LEVEL=", ""), CultureInfo.InvariantCulture);
        double pressure = double.Parse(parts[1].Replace("PRESSURE=", ""), CultureInfo.InvariantCulture);
        return (level, pressure);
    }
}
