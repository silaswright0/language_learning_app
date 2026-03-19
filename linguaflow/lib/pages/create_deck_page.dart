import 'package:flutter/material.dart';

class CreateDeckPage extends StatelessWidget {
  const CreateDeckPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Create Deck'),
        shape: Border.all(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the name of your deck',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            _buildDeckNameField(),
            const SizedBox(height: 16),
            const Text(
              'New cards per day (daily new card goal)',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            _buildNewCardsPerDayField(),
            const SizedBox(height: 16),
            _buildCreateDeckButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDeckNameField() {
    return TextField(
      decoration: InputDecoration(
        labelText: 'E.g. Anglais (English)',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildNewCardsPerDayField() {
    return TextField(
      decoration: InputDecoration(
        labelText: 'E.g. 120 (can modify later)',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildCreateDeckButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        child: const Text(
          'Create Deck',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
