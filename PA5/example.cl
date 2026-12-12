class Counter {
  n:Int <- 2;
  step():Int { n <- n + 1 };
  fresh():SELF_TYPE { new SELF_TYPE };
};

class PairCounter inherits Counter {
  start:Int <- n * 2;
  step():Int { n <- n + 2 };
  initial():Int { start };
};

class Main inherits IO {
  count:Int;
  flag:Bool;
  text:String;
  empty:Object;

  factorial(n:Int):Int {
    if n <= 1 then 1 else n * factorial(n - 1) fi
  };

  show(x:Int):SELF_TYPE { out_int(x).out_string(" ") };

  main():Object {{
    if isvoid empty then
      if not flag then show(count + text.length()) else abort() fi
    else abort() fi;
    let c:Counter <- (new PairCounter).fresh() in {
      show(c.step());
      show(c@Counter.step());
      case c of
        base:Counter => abort();
        pair:PairCounter => show(pair.initial());
      esac;
    };
    let count:Int <- count + 3 in {
      while 0 < count loop count <- count - 1 pool;
      show(count);
    };
    show(factorial(5));
    show((~6 + 14) / 2);
    let s:String <- "CO".concat("OL") in
      if s = "COOL" then out_string(s.substr(1, 2)) else abort() fi;
    out_string("\n");
  }};
};
