namespace Benchmarks;

internal sealed class NBody : Benchmark
{
  public override bool InnerBenchmarkLoop(int innerIterations)
  {
    NBodySystem system = new();
    for (int i = 0; i < innerIterations; i++)
    {
      system.Advance(0.01);
    }

    return VerifyResult(system.Energy(), innerIterations);
  }

  private bool VerifyResult(double result, int innerIterations)
  {
    if (innerIterations == 1)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.16907495402506745;
    }
    if (innerIterations == 1000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.169087605234606;
    }
    if (innerIterations == 2500)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.16904494640912998;
    }
    if (innerIterations == 6000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.16906451438666262;
    }
    if (innerIterations == 15000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.169057006678299;
    }
    if (innerIterations == 40000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.16905240492390325;
    }
    if (innerIterations == 100000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.16907985939165887;
    }
    if (innerIterations == 250000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.1690859889909308;
    }
    if (innerIterations == 600000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.16909732952327347;
    }
    if (innerIterations == 1500000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.1690571525383204;
    }
    if (innerIterations == 4000000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.1690492626284344;
    }
    if (innerIterations == 10000000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.1690778416543499;
    }
    if (innerIterations == 16000000)
    {
      // ReSharper disable once CompareOfFloatsByEqualityOperator
      return result == -0.1690175726653723;
    }

    Console.WriteLine($"No verification result for {innerIterations} found");
    Console.WriteLine($"Result is: {result}");
    return false;
  }

  public override object Execute() => throw new InvalidOperationException("Execute should not be called for NBody benchmark.");

  public override bool VerifyResult(object result) => throw new InvalidOperationException("VerifyResult(object) should not be called for NBody benchmark.");
}

internal sealed class Body(double x, double y, double z, double vx, double vy, double vz, double mass)
{
  private const double Pi = 3.141592653589793;
  private const double SolarMass = 4 * Pi * Pi;
  private const double DaysPerYear = 365.24;

  public double X { get; set; } = x;
  public double Y { get; set; } = y;
  public double Z { get; set; } = z;
  public double Vx { get; set; } = vx * DaysPerYear;
  public double Vy { get; set; } = vy * DaysPerYear;
  public double Vz { get; set; } = vz * DaysPerYear;
  public double Mass { get; } = mass * SolarMass;

  public static Body Jupiter => new(
      4.84143144246472090e+00,
      -1.16032004402742839e+00,
      -1.03622044471123109e-01,
      1.66007664274403694e-03,
      7.69901118419740425e-03,
      -6.90460016972063023e-05,
      9.54791938424326609e-04);

  public static Body Saturn => new(
      8.34336671824457987e+00,
      4.12479856412430479e+00,
      -4.03523417114321381e-01,
      -2.76742510726862411e-03,
      4.99852801234917238e-03,
      2.30417297573763929e-05,
      2.85885980666130812e-04);

  public static Body Uranus => new(
      1.28943695621391310e+01,
      -1.51111514016986312e+01,
      -2.23307578892655734e-01,
      2.96460137564761618e-03,
      2.37847173959480950e-03,
      -2.96589568540237556e-05,
      4.36624404335156298e-05);

  public static Body Neptune => new(
      1.53796971148509165e+01,
      -2.59193146099879641e+01,
      1.79258772950371181e-01,
      2.68067772490389322e-03,
      1.62824170038242295e-03,
      -9.51592254519715870e-05,
      5.15138902046611451e-05);

  public static Body Sun => new(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0);

  internal void OffsetMomentum(double px, double py, double pz)
  {
    Vx = -px / SolarMass;
    Vy = -py / SolarMass;
    Vz = -pz / SolarMass;
  }
}

internal sealed class NBodySystem
{
  private readonly Body[] _bodies;

  public NBodySystem()
  {
    _bodies = CreateBodies();
  }

  private Body[] CreateBodies()
  {
    Body[] bodies = [Body.Sun, Body.Jupiter, Body.Saturn, Body.Uranus, Body.Neptune];

    double px = 0.0;
    double py = 0.0;
    double pz = 0.0;

    foreach (Body b in bodies)
    {
      px += b.Vx * b.Mass;
      py += b.Vy * b.Mass;
      pz += b.Vz * b.Mass;
    }

    bodies[0].OffsetMomentum(px, py, pz);

    return bodies;
  }

  public void Advance(double dt)
  {
    for (int i = 0; i < _bodies.Length; i++)
    {
      Body iBody = _bodies[i];
      for (int j = i + 1; j < _bodies.Length; j++)
      {
        Body jBody = _bodies[j];
        double dx = iBody.X - jBody.X;
        double dy = iBody.Y - jBody.Y;
        double dz = iBody.Z - jBody.Z;

        double dSquared = dx * dx + dy * dy + dz * dz;
        double distance = Math.Sqrt(dSquared);
        double mag = dt / (dSquared * distance);

        iBody.Vx -= dx * jBody.Mass * mag;
        iBody.Vy -= dy * jBody.Mass * mag;
        iBody.Vz -= dz * jBody.Mass * mag;

        jBody.Vx += dx * iBody.Mass * mag;
        jBody.Vy += dy * iBody.Mass * mag;
        jBody.Vz += dz * iBody.Mass * mag;
      }
    }

    foreach (Body body in _bodies)
    {
      body.X += dt * body.Vx;
      body.Y += dt * body.Vy;
      body.Z += dt * body.Vz;
    }
  }

  public double Energy()
  {
    double e = 0.0;

    for (int i = 0; i < _bodies.Length; i++)
    {
      Body iBody = _bodies[i];
      e += 0.5 * iBody.Mass
               * (iBody.Vx * iBody.Vx +
                  iBody.Vy * iBody.Vy +
                  iBody.Vz * iBody.Vz);

      for (int j = i + 1; j < _bodies.Length; j++)
      {
        Body jBody = _bodies[j];
        double dx = iBody.X - jBody.X;
        double dy = iBody.Y - jBody.Y;
        double dz = iBody.Z - jBody.Z;

        double distance = Math.Sqrt(dx * dx + dy * dy + dz * dz);
        e -= iBody.Mass * jBody.Mass / distance;
      }
    }

    return e;
  }
}

