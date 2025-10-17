import 'dart:async';

import 'package:flutter/material.dart';
import 'dart:math';
//import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(MathematicalGameApp());
}

class MathematicalGameApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Challenge Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
 // final AudioPlayer audioPlayer = AudioPlayer();
  final Random random = Random();
  
  // Variáveis do jogo
  List<int?> numberSoup = [];
  List<String> currentOperation = [];
  List<int?> selectedNumbers = [];
  List<int> selectedIndices = [];
  List<String> operator = ['+', '-', '×', '÷'];
  int score = 0;
  int timeLeft = 0;
  Timer? gameTimer;
  Timer? operationTimer;
  bool gameActive = false;
  int currentDifficulty = 1;
  int correctAnswers = 0;
  late AnimationController _animationController;
  List<bool> pulseAnimations = [];
  
  // Configurações
  static const int totalNumbers = 100;
  static const int maxNumber = 10;
  static const int easyTime = 10;
  static const int mediumTime = 15;
  static const int hardTime = 20;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    initializeGame();
  }
  
  void initializeGame() {
    generateNumberSoup();
    generateNewOperation();
    startGame();
  }
  
  void generateNumberSoup() {
    setState(() {
      numberSoup = List.generate(totalNumbers, (_) => random.nextInt(maxNumber + 1));
      pulseAnimations = List.generate(totalNumbers, (_) => false);
    });
  }
  
  void generateNewOperation() {
    setState(() {
      selectedNumbers = [];
      selectedIndices = [];
      
      // Balancear melhor as dificuldades
      if (correctAnswers >= 8) {
        currentDifficulty = 3; // Difícil
      } else if (correctAnswers >= 4) {
        currentDifficulty = 2; // Médio
      } else {
        currentDifficulty = 1; // Fácil
      }
      
      // 20% de chance de aumentar a dificuldade mais cedo
      if (correctAnswers > 3 && random.nextDouble() < 0.2) {
        currentDifficulty = (currentDifficulty % 3) + 1;
      }
      
      // Gerar operação baseada na dificuldade
      currentOperation = generateMathOperation(currentDifficulty);
      
      // Definir tempo baseado na dificuldade
      timeLeft = currentDifficulty == 1 ? easyTime : 
                 currentDifficulty == 2 ? mediumTime : hardTime;
    });
  }
  
  List<String> generateMathOperation(int difficulty) {
    List<String> operation = [];
    int attempts = 0;
    const maxAttempts = 10;
    
    // Tentar gerar uma operação válida
    while (attempts < maxAttempts) {
      attempts++;
      
      switch (difficulty) {
        case 1: // Fácil: uma operação simples
          int num1 = random.nextInt(9) + 1; // 1-9
          int num2 = random.nextInt(9) + 1; // 1-9
          int result;
          String operador;
          
          if (random.nextBool()) {
            // Adição
            result = num1 + num2;
            operador = operator[0];
            // Garantir que resultado não passe de 10
            if (result > 10) {
              num1 = random.nextInt(5) + 1;
              num2 = random.nextInt(5) + 1;
              result = num1 + num2;
            }
          } else {
            // Subtração (garantir resultado não negativo)
            result = num1 - num2;
            if (result < 0) {
              int temp = num1;
              num1 = num2;
              num2 = temp;
              result = num1 - num2;
            }
            operador = operator[1];
          }
          
          // Verificar se os números existem na sopa
          if (numberSoup.where((n) => n == num1).length >= 1 && 
              numberSoup.where((n) => n == num2).length >= 1) {
            operation = ['___', operador, '___', '=', result.toString()];
            return operation;
          }
          break;
          
        case 2: // Médio: duas operações
          int num1 = random.nextInt(7) + 1; // 1-7
          int num2 = random.nextInt(7) + 1; // 1-7
          int num3 = random.nextInt(7) + 1; // 1-7
          
          // Garantir que o resultado final seja entre 0 e 10
          int intermediate = num1 + num2;
          int result = intermediate - num3;
          
          // Ajustar se necessário
          if (result < 0 || result > 10) {
            num1 = random.nextInt(5) + 1;
            num2 = random.nextInt(5) + 1;
            num3 = random.nextInt(5) + 1;
            intermediate = num1 + num2;
            result = intermediate - num3;
            
            if (result < 0) {
              // Trocar operação se ainda der negativo
              intermediate = num1 - num2;
              if (intermediate < 0) {
                int temp = num1;
                num1 = num2;
                num2 = temp;
                intermediate = num1 - num2;
              }
              result = intermediate + num3;
              if (result <= 10 && 
                  numberSoup.where((n) => n == num1).length >= 1 &&
                  numberSoup.where((n) => n == num2).length >= 1 &&
                  numberSoup.where((n) => n == num3).length >= 1) {
                operation = ['___', '-', '___', '+', '___', '=', result.toString()];
                return operation;
              }
            }
          }
          
          if (result >= 0 && result <= 10 &&
              numberSoup.where((n) => n == num1).length >= 1 &&
              numberSoup.where((n) => n == num2).length >= 1 &&
              numberSoup.where((n) => n == num3).length >= 1) {
            operation = ['___', '+', '___', '-', '___', '=', result.toString()];
            return operation;
          }
          break;
          
        case 3: // Difícil: multiplicação/divisão
          if (random.nextBool()) {
            // Multiplicação
            int num1 = random.nextInt(5) + 1; // 1-5
            int num2 = random.nextInt(3) + 1; // 1-3 (para manter resultado ≤ 10)
            int result = num1 * num2;
            
            if (result <= 10 &&
                numberSoup.where((n) => n == num1).length >= 1 &&
                numberSoup.where((n) => n == num2).length >= 1) {
              operation = ['___', '×', '___', '=', result.toString()];
              return operation;
            }
          } else {
            // Divisão (garantir divisão exata)
            int divisor = random.nextInt(4) + 2; // 2-5
            int result = random.nextInt(5) + 1; // 1-5
            int dividend = result * divisor;
            
            if (dividend <= 10 &&
                numberSoup.where((n) => n == dividend).length >= 1 &&
                numberSoup.where((n) => n == divisor).length >= 1) {
              operation = ['___', '÷', '___', '=', result.toString()];
              return operation;
            }
          }
          break;
      }
    }
    
    // Se não conseguir gerar após várias tentativas, voltar para fácil
    if (difficulty > 1) {
      return generateMathOperation(1);
    }
    
    // Último recurso: operação simples de adição
    return ['___', '+', '___', '=', '5'];
  }
  
  void startGame() {
    setState(() {
      gameActive = true;
      score = 0;
      correctAnswers = 0;
    });
    startTimers();
  }
  
  void startTimers() {
    // Cancelar timers anteriores
    gameTimer?.cancel();
    operationTimer?.cancel();
    
    // Timer principal do jogo
    gameTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!gameActive) {
        timer.cancel();
        return;
      }
      
      setState(() {
        timeLeft--;
      });
      
      if (timeLeft <= 0) {
        timer.cancel();
        endGame();
      }
    });
  }
  
  void selectNumber(int index) {
    if (!gameActive || 
        selectedIndices.contains(index) || 
        numberSoup[index] == null) return;
    
    setState(() {
      selectedIndices.add(index);
      selectedNumbers.add(numberSoup[index]);
      
      // Animação de seleção
      pulseAnimations[index] = true;
      Future.delayed(Duration(milliseconds: 200), () {
        setState(() {
          pulseAnimations[index] = false;
        });
      });
      
      // Verificar se todos os espaços foram preenchidos
      int blankCount = currentOperation.where((element) => element == '___').length;
      if (selectedNumbers.length == blankCount) {
        checkAnswer();
      }
    });
  }
  
  void checkAnswer() {
    bool isCorrect = verifyOperation();
    
    if (isCorrect) {
      playSound('correct');
      setState(() {
        // Pontuação baseada na dificuldade
        score += currentDifficulty;
        correctAnswers++;
        
        // Remover números usados da sopa
        for (int index in selectedIndices) {
          numberSoup[index] = null;
        }
      });
      
      // Animação de acerto
      _animationController.forward(from: 0.0);
      
      // Nova operação após breve delay (reduzido)
      Future.delayed(Duration(milliseconds: 800), () {
        if (gameActive) {
          generateNewOperation();
          startTimers(); // Reiniciar timer imediatamente
        }
      });
    } else {
      playSound('wrong');
      setState(() {
        selectedNumbers = [];
        selectedIndices = [];
      });
    }
  }
  
  bool verifyOperation() {
    List<int> numbers = List.from(selectedNumbers.whereType<int>());
    List<String> operation = List.from(currentOperation);
    
    if (numbers.length != selectedNumbers.length) return false;
    
    // Substituir blanks pelos números selecionados
    for (int i = 0; i < operation.length; i++) {
      if (operation[i] == '___' && numbers.isNotEmpty) {
        operation[i] = numbers.removeAt(0).toString();
      }
    }
    
    // Calcular resultado
    try {
      double result = evaluateExpression(operation);
      double expected = double.parse(operation.last);
      
      return (result - expected).abs() < 0.001;
    } catch (e) {
      return false;
    }
  }
  
  double evaluateExpression(List<String> expression) {
    // Remover o '=' e o resultado final
    List<String> parts = expression.sublist(0, expression.length - 2);
    
    // Primeira passada: multiplicação e divisão
    for (int i = 1; i < parts.length; i += 2) {
      if (parts[i] == '×' || parts[i] == '÷') {
        double left = double.parse(parts[i - 1]);
        double right = double.parse(parts[i + 1]);
        double result;
        
        if (parts[i] == '×') {
          result = left * right;
        } else {
          result = left / right;
        }
        
        parts.replaceRange(i - 1, i + 2, [result.toString()]);
        i -= 2;
      }
    }
    
    // Segunda passada: adição e subtração
    double total = double.parse(parts[0]);
    for (int i = 1; i < parts.length; i += 2) {
      double next = double.parse(parts[i + 1]);
      
      if (parts[i] == '+') {
        total += next;
      } else {
        total -= next;
      }
    }
    
    return total;
  }
  
  void playSound(String type) async {
    try {
      if (type == 'correct') {
        print('🔊 Som de acerto!');
      } else {
        print('🔊 Som de erro!');
      }
    } catch (e) {
      print('Erro ao reproduzir som: $e');
    }
  }
  
  void endGame() {
    setState(() {
      gameActive = false;
      gameTimer?.cancel();
      operationTimer?.cancel();
    });
  }
  
  @override
  void dispose() {
    gameTimer?.cancel();
    operationTimer?.cancel();
    _animationController.dispose();
   // audioPlayer.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Math Challenge Pro'),
        backgroundColor: Colors.blue[700],
        actions: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Score: $score',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Restantes: ${numberSoup.where((n) => n != null).length}',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Timer e Dificuldade
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tempo: ${timeLeft}s',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Container(
                        height: 8,
                        width: double.infinity,
                        child: LinearProgressIndicator(
                          value: timeLeft / (currentDifficulty == 1 ? easyTime : 
                                            currentDifficulty == 2 ? mediumTime : hardTime),
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            timeLeft > 3 ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                Chip(
                  label: Text(
                    '${['Fácil', 'Médio', 'Difícil'][currentDifficulty - 1]}',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: currentDifficulty == 1 ? Colors.green : 
                                 currentDifficulty == 2 ? Colors.orange : Colors.red,
                ),
              ],
            ),
          ),
          
          // Operação atual com animação
          ScaleTransition(
            scale: Tween(begin: 0.9, end: 1.0).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Curves.elasticOut,
              ),
            ),
            child: Container(
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: currentOperation.asMap().entries.map((entry) {
                  int index = entry.key;
                  String part = entry.value;
                  
                  if (part == '___') {
                    int blankIndex = currentOperation.sublist(0, index).where((p) => p == '___').length;
                    bool isFilled = blankIndex < selectedNumbers.length;
                    
                    return Container(
                      width: 50,
                      height: 35,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.blue, width: 2),
                        borderRadius: BorderRadius.circular(16),
                        color: isFilled ? Colors.blue[100] : Colors.white,
                        boxShadow: [
                          if (isFilled)
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                        ],
                      ),
                      
                      child: Center(
                        child: Text(
                          isFilled ? selectedNumbers[blankIndex].toString() : '?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[800],
                          ),
                        ),
                      ),
                    );
                  } else {
                    // Operadores e resultados
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        part,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                    );
                  }
                }).toList(),
              ),
            ),
          ),
          
          // Sopa de números em grid com círculos menores
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 10,
                  crossAxisSpacing: 1,
                  mainAxisSpacing: 1,
                  childAspectRatio: 1.0,
                ),
                itemCount: numberSoup.length,
                itemBuilder: (context, index) {
                  if (numberSoup[index] == null) {
                    return SizedBox.shrink();
                  }
                  
                  bool isSelected = selectedIndices.contains(index);
                  
                  return AnimatedScale(
                    duration: Duration(milliseconds: 150),
                    scale: pulseAnimations[index] ? 1.15 : 1.0,
                    child: GestureDetector(
                      onTap: () => selectNumber(index),
                      child: Container(
                        width: 28, // Tamanho reduzido
                        height: 28, // Tamanho reduzido
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue[300] : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.blue : Colors.grey[400]!,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              blurRadius: 2,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                        // Os numeros dos círculos
                        child: Center(
                          child: Text(
                            numberSoup[index].toString(),
                            style: TextStyle(
                              fontSize: 20, // Fonte reduzida
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          
          // Controles
          if (!gameActive)
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 10,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Fim do Jogo!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Pontuação Final: $score',
                    style: TextStyle(fontSize: 20),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Respostas Corretas: $correctAnswers',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: initializeGame,
                    icon: Icon(Icons.refresh, color: Colors.white),
                    label: Text('Jogar Novamente', style: TextStyle(color: Colors.white, fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      backgroundColor: Colors.blue[700],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}