namespace Benchmarks;

internal sealed class Permute : Benchmark
{
  private int _count;
  private int _checksum;
  private int[] _v = null!;

  public override object Execute()
  {
    _count = 0;
    _checksum = 0;
    _v = [0, 1, 2, 3, 4, 5, 6];
    CalculatePermutations(7);
    return _checksum;
  }

  private void CalculatePermutations(int n)
  {
    _count++;
    if (n != 1)
    {
      CalculatePermutations(n - 1);
      for (int i = n - 2; i >= 0; i--)
      {
        Swap(n - 1, i);
        CalculatePermutations(n - 1);
        Swap(n - 1, i);
      }
    }
    else
    {
      _checksum = ((_checksum * 31) + _v[0]) & 65535;
    }
  }

  private void Swap(int i, int j)
  {
    int tmp = _v[i];
    _v[i] = _v[j];
    _v[j] = tmp;
  }

  public override bool VerifyResult(object result) => (int)result == 720 && _count == 8660;
}
