namespace Benchmarks;

internal sealed class List : Benchmark
{
  private sealed class Element(int v, Element? n)
  {
    public Element? Next { get; } = n;

    public int Sum()
    {
      if (Next == null)
      {
        return v;
      }

      return v + Next.Sum();
    }

    public int Length()
    {
      if (Next == null)
      {
        return 1;
      }

      return 1 + Next.Length();
    }
  }

  private int _takCount;

  public override object Execute()
  {
    _takCount = 0;
    Element? result = Tak(MakeList(15), MakeList(10), MakeList(6));
    return result!.Length() + result!.Sum();
  }

  private Element? MakeList(int length)
  {
    if (length == 0)
    {
      return null;
    }

    return new(length, MakeList(length - 1));
  }

  private bool IsShorterThan(Element? x, Element? y)
  {
    Element? xTail = x;
    Element? yTail = y;

    while (yTail != null)
    {
      if (xTail == null)
      {
        return true;
      }

      xTail = xTail.Next;
      yTail = yTail.Next;
    }

    return false;
  }

  private Element? Tak(Element? x, Element? y, Element? z)
  {
    _takCount += 1;
    if (IsShorterThan(y, x))
    {
      return Tak(Tak(x!.Next, y, z), Tak(y!.Next, z, x), Tak(z!.Next, x, y));
    }

    return z;
  }

  public override bool VerifyResult(object result) => 65 == (int)result && 2809 == _takCount;
}
