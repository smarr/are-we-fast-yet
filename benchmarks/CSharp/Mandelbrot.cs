namespace Benchmarks;

internal sealed class Mandelbrot : Benchmark
{
  public override bool InnerBenchmarkLoop(int innerIterations) => VerifyResult(CalculateMandelbrot(innerIterations), innerIterations);

  public override object Execute() => throw new InvalidOperationException("Execute should not be called for Mandelbrot benchmark.");

  public override bool VerifyResult(object result) => throw new InvalidOperationException("VerifyResult(object) should not be called for Mandelbrot benchmark.");

  private bool VerifyResult(int result, int innerIterations)
  {
    if (innerIterations == 1)
    {
      return result == 128;
    }
    if (innerIterations == 30)
    {
      return result == 13243;
    }
    if (innerIterations == 50)
    {
      return result == 37233;
    }
    if (innerIterations == 80)
    {
      return result == 84972;
    }
    if (innerIterations == 130)
    {
      return result == 232154;
    }
    if (innerIterations == 220)
    {
      return result == 639352;
    }
    if (innerIterations == 370)
    {
      return result == 1785368;
    }
    if (innerIterations == 500)
    {
      return result == 3233055;
    }
    if (innerIterations == 600)
    {
      return result == 4605659;
    }
    if (innerIterations == 750)
    {
      return result == 7201862;
    }
    if (innerIterations == 1000)
    {
      return result == 12761391;
    }
    if (innerIterations == 1700)
    {
      return result == 36933170;
    }
    if (innerIterations == 2800)
    {
      return result == 99817673;
    }

    Console.WriteLine($"No verification result for {innerIterations} found");
    Console.WriteLine($"Result is: {result}");
    return false;
  }

  private int CalculateMandelbrot(int size)
  {
    int sum = 0;
    int byteAcc = 0;
    int bitNum = 0;

    int y = 0;

    while (y < size)
    {
      double ci = 2.0 * y / size - 1.0;
      int x = 0;

      while (x < size)
      {
        double zrzr = 0.0;
        double zi = 0.0;
        double zizi = 0.0;
        double cr = 2.0 * x / size - 1.5;

        int z = 0;
        bool notDone = true;
        int escape = 0;
        while (notDone && z < 50)
        {
          double zr = zrzr - zizi + cr;
          zi = 2.0 * zr * zi + ci;

          // preserve recalculation
          zrzr = zr * zr;
          zizi = zi * zi;

          if (zrzr + zizi > 4.0)
          {
            notDone = false;
            escape = 1;
          }

          z += 1;
        }

        byteAcc = (byteAcc << 1) + escape;
        bitNum += 1;

        // Code is very similar for these cases, but using separate blocks
        // ensures we skip the shifting when it's unnecessary, which is most cases.
        if (bitNum == 8)
        {
          sum += byteAcc;
          byteAcc = 0;
          bitNum = 0;
        }
        else if (x == size - 1)
        {
          byteAcc <<= 8 - bitNum;
          sum += byteAcc;
          byteAcc = 0;
          bitNum = 0;
        }

        x += 1;
      }

      y += 1;
    }

    return sum;
  }
}
